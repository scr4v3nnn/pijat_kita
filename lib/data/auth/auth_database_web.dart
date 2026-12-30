import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'auth_database.dart';
import 'auth_user.dart';

/// Backend auth untuk Flutter Web: daftar akun disimpan sebagai JSON di
/// `localStorage` (lewat shared_preferences), jadi tetap ada setelah refresh.
AuthDatabase createAuthDatabase() => PrefsAuthDatabase();

class PrefsAuthDatabase implements AuthDatabase {
  static const String _key = 'pk_auth_users';

  List<AuthUser> _cache = <AuthUser>[];

  @override
  Future<void> init() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_key);
    if (raw == null || raw.trim().isEmpty) {
      _cache = <AuthUser>[];
      return;
    }
    try {
      final List<Object?> decoded = jsonDecode(raw) as List<Object?>;
      _cache = decoded
          .map((Object? e) => AuthUser.fromMap(e! as Map<String, Object?>))
          .toList();
    } catch (_) {
      _cache = <AuthUser>[];
    }
  }

  Future<void> _flush() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(_cache.map((AuthUser u) => u.toMap()).toList()),
    );
  }

  @override
  Future<List<AuthUser>> allUsers() async =>
      List<AuthUser>.unmodifiable(_cache);

  @override
  Future<AuthUser?> findByPhone(String phone) async {
    for (final AuthUser u in _cache) {
      if (u.phone == phone) return u;
    }
    return null;
  }

  @override
  Future<AuthUser?> findById(String id) async {
    for (final AuthUser u in _cache) {
      if (u.id == id) return u;
    }
    return null;
  }

  @override
  Future<void> insertUser(AuthUser user) async {
    _cache.add(user);
    await _flush();
  }

  @override
  Future<void> updateUser(AuthUser user) async {
    final int i = _cache.indexWhere((AuthUser u) => u.id == user.id);
    if (i >= 0) {
      _cache[i] = user;
      await _flush();
    }
  }

  @override
  Future<void> clear() async {
    _cache.clear();
    await _flush();
  }
}
