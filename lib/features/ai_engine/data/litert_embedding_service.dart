import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_litert/flutter_litert.dart';

import '../../../core/utils/cosine_similarity.dart';
import '../domain/embedding_service.dart';
import 'sentencepiece_tokenizer.dart';

/// On-device text embedding implementation powered by `flutter_litert`
/// (Google AI Edge LiteRT `.tflite` + SentencePiece tokenizer).
class LiteRtEmbeddingService implements EmbeddingService {
  LiteRtEmbeddingService({
    required this.modelPath,
    required this.tokenizerPath,
    required this.modelId,
    this.threads = 4,
    this.queryPrefix = 'title: none | text: ',
  });

  final String modelPath;
  final String tokenizerPath;
  @override
  final String modelId;
  final int threads;
  final String queryPrefix;

  Interpreter? _interpreter;
  SentencePieceTokenizer? _tokenizer;

  @override
  bool get isLoaded => _interpreter != null && _tokenizer != null;

  @override
  Future<void> load() async {
    if (isLoaded) return;
    final modelFile = File(modelPath);
    final tokenizerFile = File(tokenizerPath);
    if (!await modelFile.exists()) {
      throw FileSystemException('LiteRT embedding model not found', modelPath);
    }
    if (!await tokenizerFile.exists()) {
      throw FileSystemException(
        'SentencePiece tokenizer not found',
        tokenizerPath,
      );
    }

    final tokenizer = await SentencePieceTokenizer.fromFile(tokenizerFile);
    final options = InterpreterOptions()..threads = threads;
    try {
      final interpreter = Interpreter.fromFile(modelFile, options: options);
      _tokenizer = tokenizer;
      _interpreter = interpreter;
    } finally {
      options.delete();
    }
  }

  @override
  Future<Float32List> embed(String text) async {
    if (!isLoaded) {
      await load();
    }
    final interpreter = _interpreter!;
    final tokenizer = _tokenizer!;

    final inputTensors = interpreter.getInputTensors();
    if (inputTensors.isEmpty) {
      throw StateError('LiteRT embedding model defines zero input tensors.');
    }

    final primaryShape = inputTensors.first.shape;
    final seqLen = primaryShape.isNotEmpty ? primaryShape.last : 256;
    final rawIds = tokenizer.encode('$queryPrefix$text');
    final (paddedIds, attentionMask) = tokenizer.padOrTruncate(rawIds, seqLen);

    _writeTokenTensor(inputTensors.first, paddedIds);
    if (inputTensors.length > 1) {
      _writeTokenTensor(inputTensors[1], attentionMask);
    }

    interpreter.invoke();

    final outputTensor = interpreter.getOutputTensors().first;
    final outShape = outputTensor.shape;
    final rawBytes = outputTensor.data;
    final flat = _decodeOutputFloats(outputTensor, rawBytes);

    if (outShape.length >= 3) {
      // Shape [1, seqLen, dim] -> masked mean pool over valid sequence tokens.
      final tokens = outShape[1];
      final dim = outShape[2];
      final pooled = List<double>.filled(dim, 0.0);
      var validCount = 0;
      for (var t = 0; t < tokens && t < attentionMask.length; t++) {
        if (attentionMask[t] == 0) continue;
        validCount++;
        final base = t * dim;
        for (var d = 0; d < dim; d++) {
          pooled[d] += flat[base + d];
        }
      }
      final denom = validCount > 0 ? validCount.toDouble() : 1.0;
      for (var d = 0; d < dim; d++) {
        pooled[d] /= denom;
      }
      return l2Normalize(pooled);
    }

    return l2Normalize(flat);
  }

  void _writeTokenTensor(Tensor tensor, List<int> values) {
    final byteSize = tensor.numBytes();
    final data = ByteData(byteSize);
    switch (tensor.type) {
      case TensorType.int32:
        for (var i = 0; i < values.length && i * 4 + 4 <= byteSize; i++) {
          data.setInt32(i * 4, values[i], Endian.little);
        }
      case TensorType.int64:
        for (var i = 0; i < values.length && i * 8 + 8 <= byteSize; i++) {
          data.setInt64(i * 8, values[i], Endian.little);
        }
      case TensorType.float32:
        for (var i = 0; i < values.length && i * 4 + 4 <= byteSize; i++) {
          data.setFloat32(i * 4, values[i].toDouble(), Endian.little);
        }
      default:
        throw UnsupportedError(
          'Unsupported LiteRT embedding input tensor type: ${tensor.type}',
        );
    }
    tensor.data = data.buffer.asUint8List();
  }

  List<double> _decodeOutputFloats(Tensor tensor, Uint8List rawBytes) {
    final byteData = ByteData.sublistView(rawBytes);
    switch (tensor.type) {
      case TensorType.float32:
        final count = rawBytes.length ~/ 4;
        return List<double>.generate(
          count,
          (i) => byteData.getFloat32(i * 4, Endian.little),
          growable: false,
        );
      case TensorType.int8:
        final qp = tensor.params;
        return List<double>.generate(
          rawBytes.length,
          (i) => (rawBytes[i].toSigned(8) - qp.zeroPoint) * qp.scale,
          growable: false,
        );
      case TensorType.uint8:
        final qp = tensor.params;
        return List<double>.generate(
          rawBytes.length,
          (i) => (rawBytes[i] - qp.zeroPoint) * qp.scale,
          growable: false,
        );
      default:
        throw UnsupportedError(
          'Unsupported LiteRT embedding output tensor type: ${tensor.type}',
        );
    }
  }

  @override
  Future<void> dispose() async {
    final interp = _interpreter;
    _interpreter = null;
    _tokenizer = null;
    if (interp != null && !interp.isDeleted) {
      interp.close();
    }
  }
}
