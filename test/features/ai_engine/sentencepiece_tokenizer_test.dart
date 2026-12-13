import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:omseo/features/ai_engine/data/sentencepiece_tokenizer.dart';

List<int> _varint(int v) {
  final out = <int>[];
  var x = v & 0xFFFFFFFF;
  while (x >= 0x80) {
    out.add((x & 0x7F) | 0x80);
    x >>>= 7;
  }
  out.add(x);
  return out;
}

List<int> _lenDelimited(int field, List<int> payload) {
  return [..._varint((field << 3) | 2), ..._varint(payload.length), ...payload];
}

Uint8List _buildSyntheticModelProto() {
  final builder = BytesBuilder();

  void addPiece(String piece, double score, int type) {
    final pBytes = BytesBuilder();
    pBytes.add(_lenDelimited(1, utf8.encode(piece)));
    final f = ByteData(4)..setFloat32(0, score, Endian.little);
    pBytes.add(_varint((2 << 3) | 5));
    pBytes.add(f.buffer.asUint8List());
    pBytes.add(_varint((3 << 3) | 0));
    pBytes.add(_varint(type));
    builder.add(_lenDelimited(1, pBytes.toBytes()));
  }

  // Vocabulary indices 0..11
  addPiece('<unk>', 0.0, 2);
  addPiece('<s>', 0.0, 3);
  addPiece('</s>', 0.0, 3);
  addPiece('<pad>', 0.0, 3);
  addPiece('\u2581오늘', -1.0, 1);
  addPiece('\u2581마음', -1.2, 1);
  addPiece('이', -2.0, 1);
  addPiece('\u2581고요', -1.1, 1);
  addPiece('하', -2.2, 1);
  addPiece('다', -2.2, 1);
  addPiece('고요하다', -0.5, 1);
  addPiece('<0x21>', -8.0, 6); // byte fallback for '!'

  // TrainerSpec (field 2): unk=0, bos=1, eos=2, pad=3
  final trainer = BytesBuilder();
  trainer.add(_varint((40 << 3) | 0));
  trainer.add(_varint(0));
  trainer.add(_varint((41 << 3) | 0));
  trainer.add(_varint(1));
  trainer.add(_varint((42 << 3) | 0));
  trainer.add(_varint(2));
  trainer.add(_varint((43 << 3) | 0));
  trainer.add(_varint(3));
  builder.add(_lenDelimited(2, trainer.toBytes()));

  return builder.toBytes();
}

void main() {
  test('parses binary SentencePiece ModelProto and tokenizes Korean text', () {
    final bytes = _buildSyntheticModelProto();
    final tokenizer = SentencePieceTokenizer.fromModelProtoBytes(bytes);

    expect(tokenizer.vocabSize, 12);
    expect(tokenizer.unkId, 0);
    expect(tokenizer.bosId, 1);
    expect(tokenizer.eosId, 2);
    expect(tokenizer.padId, 3);

    // "\u2581오늘" (4), "\u2581마음" (5), "이" (6), "\u2581고요" (7), "하" (8), "다" (9), "<0x21>" (11)
    final ids = tokenizer.encode('오늘 마음이 고요하다!');
    expect(ids, [1, 4, 5, 6, 7, 8, 9, 11, 2]);

    final (padded, mask) = tokenizer.padOrTruncate(ids, 12);
    expect(padded.length, 12);
    expect(padded.sublist(9), [3, 3, 3]);
    expect(mask, [1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0]);
  });

  test('parses HuggingFace tokenizer.json vocab and added_tokens', () {
    final jsonStr = jsonEncode({
      'added_tokens': [
        {'id': 0, 'content': '<pad>'},
        {'id': 1, 'content': '<unk>'},
        {'id': 2, 'content': '<bos>'},
        {'id': 3, 'content': '<eos>'},
      ],
      'model': {
        'unk_id': 1,
        'vocab': [
          ['<pad>', 0.0],
          ['<unk>', 0.0],
          ['<bos>', 0.0],
          ['<eos>', 0.0],
          ['\u2581강물', -1.0],
          ['\u2581소리', -1.0],
        ],
      },
    });

    final tokenizer = SentencePieceTokenizer.fromTokenizerJson(jsonStr);
    final ids = tokenizer.encode('강물 소리');
    expect(ids, [2, 4, 5, 3]);
  });
}
