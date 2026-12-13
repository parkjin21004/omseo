import 'dart:io';

import 'package:crypto/crypto.dart';

/// Streaming SHA-256 helpers safe for multi-gigabyte on-device model artifacts.
abstract final class ChecksumUtils {
  /// Computes the lowercase hex SHA-256 digest of [file] in O(1) memory.
  static Future<String> computeFileSha256(File file) async {
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString().toLowerCase();
  }

  /// Returns `true` when [file]'s SHA-256 matches [expectedHex] (case-insensitive).
  static Future<bool> verifyFileSha256(File file, String expectedHex) async {
    if (!await file.exists()) return false;
    final actual = await computeFileSha256(file);
    return actual == expectedHex.trim().toLowerCase();
  }
}
