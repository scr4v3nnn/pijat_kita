import 'auth_database_web.dart'
    if (dart.library.io) 'auth_database_io.dart'
    as platform;
import 'auth_user.dart';

/// Kontrak penyimpanan akun (tabel `users`).
///
/// Implementasi: SQLite (`sqflite`) di Android/iOS, berkas JSON di desktop,
/// `localStorage` (shared_preferences) di web, dan memori saat pengujian.
abstract class AuthDatabase {
  Future<void> init();

  Future<List<AuthUser>> allUsers();

  Future<AuthUser?> findByPhone(String phone);

  Future<AuthUser?> findById(String id);

  Future<void> insertUser(AuthUser user);

  Future<void> updateUser(AuthUser user);

  Future<void> clear();
}

/// Membuat backend auth sesuai platform.
AuthDatabase createAuthDatabase() => platform.createAuthDatabase();

/// Implementasi di memori — dipakai unit/widget test dan sebagai fallback.
class MemoryAuthDatabase implements AuthDatabase {
  final List<AuthUser> _users = <AuthUser>[];

  @override
  Future<void> init() async {}

  @override
  Future<List<AuthUser>> allUsers() async =>
      List<AuthUser>.unmodifiable(_users);

  @override
  Future<AuthUser?> findByPhone(String phone) async {
    for (final AuthUser u in _users) {
      if (u.phone == phone) return u;
    }
    return null;
  }

  @override
  Future<AuthUser?> findById(String id) async {
    for (final AuthUser u in _users) {
      if (u.id == id) return u;
    }
    return null;
  }

  @override
  Future<void> insertUser(AuthUser user) async {
    _users.add(user);
  }

  @override
  Future<void> updateUser(AuthUser user) async {
    final int i = _users.indexWhere((AuthUser u) => u.id == user.id);
    if (i >= 0) _users[i] = user;
  }

  @override
  Future<void> clear() async => _users.clear();
}
