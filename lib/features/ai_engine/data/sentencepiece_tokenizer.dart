import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

class _PieceEntry {
  const _PieceEntry({
    required this.id,
    required this.score,
    required this.type,
  });

  final int id;
  final double score;
  final int type;
}

/// Pure-Dart SentencePiece Unigram tokenizer supporting both binary `.model`
/// (`ModelProto`) files and HuggingFace `tokenizer.json` files.
class SentencePieceTokenizer {
  SentencePieceTokenizer._({
    required Map<String, _PieceEntry> vocab,
    required Map<int, String> idToPiece,
    required this.unkId,
    required this.bosId,
    required this.eosId,
    required this.padId,
    required int maxPieceChars,
  })  : _vocab = vocab,
        _idToPiece = idToPiece,
        _maxPieceChars = maxPieceChars;

  final Map<String, _PieceEntry> _vocab;
  final Map<int, String> _idToPiece;
  final int unkId;
  final int bosId;
  final int eosId;
  final int padId;
  final int _maxPieceChars;

  int get vocabSize => _idToPiece.length;

  /// Loads a tokenizer from either a `.model` binary protobuf or `.json` file.
  static Future<SentencePieceTokenizer> fromFile(File file) async {
    final bytes = await file.readAsBytes();
    if (file.path.toLowerCase().endsWith('.json')) {
      return SentencePieceTokenizer.fromTokenizerJson(utf8.decode(bytes));
    }
    return SentencePieceTokenizer.fromModelProtoBytes(bytes);
  }

  /// Parses a HuggingFace `tokenizer.json` unigram/wordpiece vocabulary.
  factory SentencePieceTokenizer.fromTokenizerJson(String jsonSource) {
    final decoded = jsonDecode(jsonSource) as Map<String, dynamic>;
    final model = decoded['model'] as Map<String, dynamic>? ?? const {};
    final rawVocab = model['vocab'];

    final vocab = <String, _PieceEntry>{};
    final idToPiece = <int, String>{};
    var maxChars = 1;

    if (rawVocab is List) {
      for (var i = 0; i < rawVocab.length; i++) {
        final item = rawVocab[i];
        if (item is List && item.isNotEmpty) {
          final piece = item[0].toString();
          final score =
              item.length > 1 && item[1] is num ? (item[1] as num).toDouble() : -10.0;
          vocab[piece] = _PieceEntry(id: i, score: score, type: 1);
          idToPiece[i] = piece;
          maxChars = max(maxChars, piece.runes.length);
        }
      }
    } else if (rawVocab is Map) {
      rawVocab.forEach((key, value) {
        final piece = key.toString();
        final id = (value as num).toInt();
        vocab[piece] = _PieceEntry(id: id, score: -1.0 * piece.runes.length, type: 1);
        idToPiece[id] = piece;
        maxChars = max(maxChars, piece.runes.length);
      });
    }

    var unkId = model['unk_id'] is num ? (model['unk_id'] as num).toInt() : 0;
    var bosId = vocab['<bos>']?.id ?? vocab['<s>']?.id ?? -1;
    var eosId = vocab['<eos>']?.id ?? vocab['</s>']?.id ?? -1;
    var padId = vocab['<pad>']?.id ?? 0;

    final addedTokens = decoded['added_tokens'];
    if (addedTokens is List) {
      for (final raw in addedTokens) {
        if (raw is! Map) continue;
        final content = raw['content']?.toString();
        final id = raw['id'] is num ? (raw['id'] as num).toInt() : null;
        if (content == null || id == null) continue;
        vocab.putIfAbsent(content, () => _PieceEntry(id: id, score: 0.0, type: 3));
        idToPiece[id] = content;
        if (content == '<unk>' || content == '[UNK]') unkId = id;
        if (content == '<bos>' || content == '<s>' || content == '[CLS]') {
          bosId = id;
        }
        if (content == '<eos>' || content == '</s>' || content == '[SEP]') {
          eosId = id;
        }
        if (content == '<pad>' || content == '[PAD]') padId = id;
      }
    }

    return SentencePieceTokenizer._(
      vocab: vocab,
      idToPiece: idToPiece,
      unkId: unkId,
      bosId: bosId,
      eosId: eosId,
      padId: padId,
      maxPieceChars: maxChars,
    );
  }

  /// Parses a standard SentencePiece `ModelProto` binary protobuf.
  factory SentencePieceTokenizer.fromModelProtoBytes(Uint8List bytes) {
    final vocab = <String, _PieceEntry>{};
    final idToPiece = <int, String>{};
    var maxChars = 1;
    var pieceIndex = 0;

    var unkId = 0;
    var bosId = 1;
    var eosId = 2;
    var padId = 0;
    var sawTrainerIds = false;

    final reader = _ProtoReader(bytes);
    while (!reader.isDone) {
      final tag = reader.readVarint();
      final field = tag >>> 3;
      final wireType = tag & 0x07;

      if (field == 1 && wireType == 2) {
        final subBytes = reader.readBytes();
        final parsed = _parseSentencePiece(subBytes);
        final piece = parsed.$1;
        final score = parsed.$2;
        final type = parsed.$3;
        if (piece != null) {
          vocab[piece] = _PieceEntry(id: pieceIndex, score: score, type: type);
          idToPiece[pieceIndex] = piece;
          maxChars = max(maxChars, piece.runes.length);
        }
        pieceIndex++;
      } else if (field == 2 && wireType == 2) {
        final subBytes = reader.readBytes();
        final trainer = _parseTrainerSpec(subBytes);
        if (trainer.unkId != null) {
          unkId = trainer.unkId!;
          sawTrainerIds = true;
        }
        if (trainer.bosId != null) {
          bosId = trainer.bosId!;
          sawTrainerIds = true;
        }
        if (trainer.eosId != null) {
          eosId = trainer.eosId!;
          sawTrainerIds = true;
        }
        if (trainer.padId != null) {
          padId = trainer.padId!;
          sawTrainerIds = true;
        }
      } else {
        reader.skipField(wireType);
      }
    }

    if (!sawTrainerIds) {
      unkId = vocab['<unk>']?.id ?? 0;
      bosId = vocab['<s>']?.id ?? vocab['<bos>']?.id ?? -1;
      eosId = vocab['</s>']?.id ?? vocab['<eos>']?.id ?? -1;
      padId = vocab['<pad>']?.id ?? 0;
    }

    return SentencePieceTokenizer._(
      vocab: vocab,
      idToPiece: idToPiece,
      unkId: unkId,
      bosId: bosId,
      eosId: eosId,
      padId: padId,
      maxPieceChars: maxChars,
    );
  }

  /// Encodes [text] into integer token IDs using Unigram Viterbi segmentation.
  List<int> encode(
    String text, {
    bool addBos = true,
    bool addEos = true,
  }) {
    final collapsed = text.trim().replaceAll(RegExp(r'\s+'), '\u2581');
    final result = <int>[];
    if (addBos && bosId >= 0) {
      result.add(bosId);
    }

    if (collapsed.isNotEmpty) {
      final normalized = '\u2581$collapsed';
      final chars = normalized.runes
          .map(String.fromCharCode)
          .toList(growable: false);
      final n = chars.length;
      final bestScore = List<double>.filled(n + 1, double.negativeInfinity);
      final backPtr = List<int>.filled(n + 1, -1);
      final backTokens = List<List<int>?>.filled(n + 1, null);
      bestScore[0] = 0.0;

      for (var i = 0; i < n; i++) {
        if (bestScore[i].isInfinite) continue;

        var matchedSingleChar = false;
        final upper = min(n, i + _maxPieceChars);
        final buf = StringBuffer();

        for (var j = i + 1; j <= upper; j++) {
          buf.write(chars[j - 1]);
          final sub = buf.toString();
          final entry = _vocab[sub];
          if (entry != null && (entry.type == 1 || entry.type == 4)) {
            if (j == i + 1) matchedSingleChar = true;
            final candidateScore = bestScore[i] + entry.score;
            if (candidateScore > bestScore[j]) {
              bestScore[j] = candidateScore;
              backPtr[j] = i;
              backTokens[j] = [entry.id];
            }
          }
        }

        if (!matchedSingleChar) {
          final fallbackIds = _byteOrUnkFallback(chars[i]);
          final penalty = fallbackIds.first == unkId ? -100.0 : -20.0 * fallbackIds.length;
          final candidateScore = bestScore[i] + penalty;
          if (candidateScore > bestScore[i + 1]) {
            bestScore[i + 1] = candidateScore;
            backPtr[i + 1] = i;
            backTokens[i + 1] = fallbackIds;
          }
        }
      }

      final reversedSegments = <List<int>>[];
      var cursor = n;
      while (cursor > 0) {
        final prev = backPtr[cursor];
        final tokens = backTokens[cursor];
        if (prev < 0 || tokens == null) {
          reversedSegments.add([unkId]);
          cursor--;
        } else {
          reversedSegments.add(tokens);
          cursor = prev;
        }
      }
      for (var i = reversedSegments.length - 1; i >= 0; i--) {
        result.addAll(reversedSegments[i]);
      }
    }

    if (addEos && eosId >= 0) {
      result.add(eosId);
    }
    return result;
  }

  /// Truncates or right-pads [ids] to [seqLen] and returns `(paddedIds, mask)`.
  (List<int>, List<int>) padOrTruncate(List<int> ids, int seqLen) {
    final effectivePad = padId >= 0 ? padId : 0;
    final trimmed = ids.length > seqLen ? ids.sublist(0, seqLen) : ids;
    final mask = List<int>.filled(seqLen, 0);
    final padded = List<int>.filled(seqLen, effectivePad);
    for (var i = 0; i < trimmed.length; i++) {
      padded[i] = trimmed[i];
      mask[i] = 1;
    }
    return (padded, mask);
  }

  List<int> _byteOrUnkFallback(String singleChar) {
    final utf8Bytes = utf8.encode(singleChar);
    final byteIds = <int>[];
    for (final b in utf8Bytes) {
      final hex = b.toRadixString(16).toUpperCase().padLeft(2, '0');
      final entry = _vocab['<0x$hex>'];
      if (entry == null) {
        return [unkId];
      }
      byteIds.add(entry.id);
    }
    return byteIds.isEmpty ? [unkId] : byteIds;
  }

  static (String?, double, int) _parseSentencePiece(Uint8List bytes) {
    String? piece;
    var score = 0.0;
    var type = 1;
    final reader = _ProtoReader(bytes);
    while (!reader.isDone) {
      final tag = reader.readVarint();
      final field = tag >>> 3;
      final wireType = tag & 0x07;
      if (field == 1 && wireType == 2) {
        piece = utf8.decode(reader.readBytes(), allowMalformed: true);
      } else if (field == 2 && wireType == 5) {
        score = reader.readFloat32();
      } else if (field == 3 && wireType == 0) {
        type = reader.readVarint();
      } else {
        reader.skipField(wireType);
      }
    }
    return (piece, score, type);
  }

  static _TrainerIds _parseTrainerSpec(Uint8List bytes) {
    int? unkId;
    int? bosId;
    int? eosId;
    int? padId;
    final reader = _ProtoReader(bytes);
    while (!reader.isDone) {
      final tag = reader.readVarint();
      final field = tag >>> 3;
      final wireType = tag & 0x07;
      if (wireType == 0 && (field >= 40 && field <= 43)) {
        final value = reader.readSignedInt32Varint();
        switch (field) {
          case 40:
            unkId = value;
          case 41:
            bosId = value;
          case 42:
            eosId = value;
          case 43:
            padId = value;
        }
      } else {
        reader.skipField(wireType);
      }
    }
    return _TrainerIds(
      unkId: unkId,
      bosId: bosId,
      eosId: eosId,
      padId: padId,
    );
  }
}

class _TrainerIds {
  const _TrainerIds({
    this.unkId,
    this.bosId,
    this.eosId,
    this.padId,
  });

  final int? unkId;
  final int? bosId;
  final int? eosId;
  final int? padId;
}

class _ProtoReader {
  _ProtoReader(this._bytes);

  final Uint8List _bytes;
  int _offset = 0;

  bool get isDone => _offset >= _bytes.length;

  int readVarint() {
    var result = 0;
    var shift = 0;
    while (_offset < _bytes.length) {
      final b = _bytes[_offset++];
      result |= (b & 0x7F) << shift;
      if ((b & 0x80) == 0) {
        return result;
      }
      shift += 7;
      if (shift > 63) {
        throw const FormatException('Malformed protobuf varint');
      }
    }
    throw const FormatException('Unexpected end of protobuf stream');
  }

  int readSignedInt32Varint() {
    final raw = readVarint();
    return raw.toSigned(32);
  }

  Uint8List readBytes() {
    final length = readVarint();
    if (_offset + length > _bytes.length) {
      throw const FormatException('Protobuf length exceeds buffer bounds');
    }
    final slice = Uint8List.sublistView(_bytes, _offset, _offset + length);
    _offset += length;
    return slice;
  }

  double readFloat32() {
    if (_offset + 4 > _bytes.length) {
      throw const FormatException('Unexpected EOF reading float32');
    }
    final view = ByteData.sublistView(_bytes, _offset, _offset + 4);
    _offset += 4;
    return view.getFloat32(0, Endian.little);
  }

  void skipField(int wireType) {
    switch (wireType) {
      case 0:
        readVarint();
      case 1:
        _offset += 8;
      case 2:
        final len = readVarint();
        _offset += len;
      case 5:
        _offset += 4;
      default:
        throw FormatException('Unsupported protobuf wire type: $wireType');
    }
    if (_offset > _bytes.length) {
      throw const FormatException('Protobuf skip exceeded buffer bounds');
    }
  }
}
