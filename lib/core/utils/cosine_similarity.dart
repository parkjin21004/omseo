import 'dart:math';
import 'dart:typed_data';

import 'platform_info.dart';

/// Candidate scripture matched by vector similarity with optional recency penalty.
class ScoredScriptureCandidate {
  const ScoredScriptureCandidate({
    required this.id,
    required this.rawScore,
    required this.adjustedScore,
  });

  final String id;
  final double rawScore;
  final double adjustedScore;
}

/// Packs a [Float32List] into IEEE-754 little-endian bytes for SQLite BLOB storage.
Uint8List float32ToBytes(Float32List vector) {
  final byteData = ByteData(vector.length * 4);
  for (var i = 0; i < vector.length; i++) {
    byteData.setFloat32(i * 4, vector[i], Endian.little);
  }
  return byteData.buffer.asUint8List();
}

/// Safely decodes little-endian IEEE-754 Float32 bytes even when [bytes] has a
/// non-4-byte-aligned buffer offset (common in SQLite BLOB views).
Float32List bytesToFloat32(Uint8List bytes) {
  if (bytes.length % 4 != 0) {
    throw ArgumentError(
      'Float32 BLOB length must be a multiple of 4, got ${bytes.length}.',
    );
  }
  final count = bytes.length ~/ 4;
  final result = Float32List(count);
  final data = ByteData.sublistView(bytes);
  for (var i = 0; i < count; i++) {
    result[i] = data.getFloat32(i * 4, Endian.little);
  }
  return result;
}

/// L2-normalizes [values] into a [Float32List].
Float32List l2Normalize(List<double> values) {
  var normSq = 0.0;
  for (final v in values) {
    normSq += v * v;
  }
  final norm = sqrt(normSq);
  final out = Float32List(values.length);
  if (norm <= 1e-12) {
    return out;
  }
  final inv = 1.0 / norm;
  for (var i = 0; i < values.length; i++) {
    out[i] = values[i] * inv;
  }
  return out;
}

/// Computes cosine similarity between two equal-length [Float32List] vectors.
double cosineSimilarity(Float32List a, Float32List b) {
  if (a.length != b.length) {
    throw ArgumentError(
      'Vector dimension mismatch: ${a.length} != ${b.length}.',
    );
  }
  var dot = 0.0;
  var normA = 0.0;
  var normB = 0.0;
  for (var i = 0; i < a.length; i++) {
    final va = a[i];
    final vb = b[i];
    dot += va * vb;
    normA += va * va;
    normB += vb * vb;
  }
  final denom = sqrt(normA) * sqrt(normB);
  if (denom <= 1e-12) return 0.0;
  return dot / denom;
}

/// Ranks scripture candidate blobs against [queryVector] in a background [Isolate].
///
/// Any scripture ID present in [recentScriptureIds] receives a penalty of
/// [recentPenalty] (default `0.15` for the 14-day duplicate-prevention rule).
Future<List<ScoredScriptureCandidate>> rankScripturesInIsolate({
  required Float32List queryVector,
  required List<String> ids,
  required List<Uint8List> embeddingBlobs,
  Set<String> recentScriptureIds = const {},
  double recentPenalty = 0.15,
  int topK = 5,
}) {
  if (ids.length != embeddingBlobs.length) {
    throw ArgumentError('ids and embeddingBlobs must have identical length.');
  }
  final queryBytes = float32ToBytes(queryVector);
  final recentList = recentScriptureIds.toList(growable: false);

  return runCompute(() {
    final qVec = bytesToFloat32(queryBytes);
    final recentSet = recentList.toSet();
    final scored = <ScoredScriptureCandidate>[];

    for (var i = 0; i < ids.length; i++) {
      final candidateVec = bytesToFloat32(embeddingBlobs[i]);
      final raw = cosineSimilarity(qVec, candidateVec);
      final adjusted =
          recentSet.contains(ids[i]) ? raw - recentPenalty : raw;
      scored.add(
        ScoredScriptureCandidate(
          id: ids[i],
          rawScore: raw,
          adjustedScore: adjusted,
        ),
      );
    }

    scored.sort((a, b) => b.adjustedScore.compareTo(a.adjustedScore));
    if (topK > 0 && scored.length > topK) {
      return scored.sublist(0, topK);
    }
    return scored;
  });
}

/// Applies mild temperature sampling within the top-3 candidates whose
/// [adjustedScore] is close (within 0.08) to the top candidate, preserving
/// semantic relevance while gently varying recommendations across similar days.
ScoredScriptureCandidate selectDiversifiedTopCandidate(
  List<ScoredScriptureCandidate> ranked, {
  double temperature = 0.05,
  Random? random,
}) {
  if (ranked.isEmpty) {
    throw StateError('Cannot select from an empty candidate list.');
  }
  if (ranked.length == 1 || temperature <= 0) {
    return ranked.first;
  }

  final topScore = ranked.first.adjustedScore;
  final pool = ranked
      .take(3)
      .where((c) => (topScore - c.adjustedScore) <= 0.08)
      .toList(growable: false);

  if (pool.length <= 1) {
    return ranked.first;
  }

  final weights = <double>[];
  var weightSum = 0.0;
  for (final candidate in pool) {
    final w = exp((candidate.adjustedScore - topScore) / temperature);
    weights.add(w);
    weightSum += w;
  }

  var threshold = (random ?? Random()).nextDouble() * weightSum;
  for (var i = 0; i < pool.length; i++) {
    threshold -= weights[i];
    if (threshold <= 0) {
      return pool[i];
    }
  }
  return pool.first;
}
