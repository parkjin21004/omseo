import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:omseo/core/utils/cosine_similarity.dart';

void main() {
  group('cosine_similarity & vector utilities', () {
    test('l2Normalize scales vector to unit norm and handles zero vectors', () {
      final unit = l2Normalize([3.0, 4.0, 0.0]);
      expect(unit[0], closeTo(0.6, 1e-6));
      expect(unit[1], closeTo(0.8, 1e-6));
      expect(unit[2], closeTo(0.0, 1e-6));

      final zero = l2Normalize([0.0, 0.0, 0.0]);
      expect(zero, everyElement(0.0));
    });

    test('bytesToFloat32 safely handles unaligned Uint8List views', () {
      final original = Float32List.fromList([1.25, -0.5, 0.0, 42.125]);
      final packed = float32ToBytes(original);
      // Create a view with offset 1 (not a multiple of 4).
      final padded = Uint8List(packed.length + 3);
      padded.setRange(1, 1 + packed.length, packed);
      final unalignedView = Uint8List.sublistView(padded, 1, 1 + packed.length);

      final decoded = bytesToFloat32(unalignedView);
      for (var i = 0; i < original.length; i++) {
        expect(decoded[i], closeTo(original[i], 1e-6));
      }
    });

    test('rankScripturesInIsolate ranks and applies 14-day duplicate penalty',
        () async {
      final query = l2Normalize([1.0, 0.0, 0.0]);
      final blobs = [
        float32ToBytes(l2Normalize([0.99, 0.14, 0.0])), // very close
        float32ToBytes(l2Normalize([0.94, 0.34, 0.0])), // second best
        float32ToBytes(l2Normalize([0.1, 0.99, 0.0])), // unrelated
      ];

      final baseline = await rankScripturesInIsolate(
        queryVector: query,
        ids: ['v1', 'v2', 'v3'],
        embeddingBlobs: blobs,
        topK: 3,
      );
      expect(baseline.map((e) => e.id).toList(), ['v1', 'v2', 'v3']);
      expect(baseline.first.rawScore, greaterThan(0.98));

      final penalized = await rankScripturesInIsolate(
        queryVector: query,
        ids: ['v1', 'v2', 'v3'],
        embeddingBlobs: blobs,
        recentScriptureIds: {'v1'},
        recentPenalty: 0.15,
        topK: 3,
      );
      expect(penalized.first.id, 'v2');
      final v1Candidate = penalized.firstWhere((c) => c.id == 'v1');
      expect(
        v1Candidate.rawScore - v1Candidate.adjustedScore,
        closeTo(0.15, 1e-6),
      );
    });

    test('selectDiversifiedTopCandidate respects deterministic mode', () {
      const candidates = [
        ScoredScriptureCandidate(id: 'a', rawScore: 0.9, adjustedScore: 0.9),
        ScoredScriptureCandidate(id: 'b', rawScore: 0.89, adjustedScore: 0.89),
      ];
      final chosen = selectDiversifiedTopCandidate(
        candidates,
        temperature: 0,
        random: Random(42),
      );
      expect(chosen.id, 'a');
    });
  });
}
