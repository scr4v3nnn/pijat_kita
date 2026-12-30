import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Utilitas hashing kata sandi.
///
/// Kata sandi tidak pernah disimpan apa adanya: setiap akun punya salt acak
/// 16 byte, lalu kata sandi di-hash SHA-256 berulang (2.000 putaran) sebelum
/// disimpan ke database.
class PasswordHasher {
  const PasswordHasher._();

  static const int _iterations = 2000;

  /// Salt acak dalam bentuk base64url.
  static String generateSalt() {
    final Random random = Random.secure();
    final List<int> bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  /// Hash `salt:password` yang diulang beberapa putaran SHA-256.
  static String hash(String password, String salt) {
    List<int> digest = utf8.encode('$salt:$password');
    for (int i = 0; i < _iterations; i++) {
      digest = sha256.convert(digest).bytes;
    }
    return base64UrlEncode(digest);
  }

  /// Bandingkan kata sandi dengan hash tersimpan.
  static bool verify(String password, String salt, String expectedHash) {
    return hash(password, salt) == expectedHash;
  }
}
