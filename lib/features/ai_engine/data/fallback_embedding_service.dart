import 'dart:typed_data';

import '../../../core/utils/ko_hash_embedder.dart';
import '../domain/embedding_service.dart';

/// Built-in zero-download Korean embedding service matching the default
/// `ko-hash-768-v1` seed database (`assets/db/scriptures_seed.db`).
class KoHashEmbeddingService implements EmbeddingService {
  bool _loaded = false;

  @override
  String get modelId => KoHashEmbedder.modelId;

  @override
  bool get isLoaded => _loaded;

  @override
  Future<void> load() async {
    _loaded = true;
  }

  @override
  Future<Float32List> embed(String text) async {
    if (!_loaded) {
      await load();
    }
    return KoHashEmbedder.embed(text);
  }

  @override
  Future<void> dispose() async {
    _loaded = false;
  }
}
