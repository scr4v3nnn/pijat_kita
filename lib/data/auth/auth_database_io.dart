import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'auth_database.dart';
import 'auth_user.dart';

/// Backend auth untuk Android/iOS/Desktop/Test (platform IO).
AuthDatabase createAuthDatabase() {
  if (Platform.environment.containsKey('FLUTTER_TEST')) {
    return MemoryAuthDatabase();
  }
  if (Platform.isAndroid || Platform.isIOS) {
    return SqfliteAuthDatabase();
  }
  return JsonFileAuthDatabase();
}

/// Tabel `users` di SQLite (`sqflite`) untuk Android & iOS.
class SqfliteAuthDatabase implements AuthDatabase {
  static const String _dbName = 'pijat_kita_auth.db';
  static const int _dbVersion = 1;

  Database? _db;

  Future<Database> _database() async {
    if (_db != null) return _db!;
    final String dir = await getDatabasesPath();
    _db = await openDatabase(
      p.join(dir, _dbName),
      version: _dbVersion,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE users (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            phone TEXT NOT NULL UNIQUE,
            org_name TEXT NOT NULL DEFAULT '',
            role TEXT NOT NULL,
            password_hash TEXT NOT NULL,
            salt TEXT NOT NULL,
            created_at INTEGER NOT NULL
          )
        ''');
      },
    );
    return _db!;
  }

  @override
  Future<void> init() async {
    await _database();
  }

  @override
  Future<List<AuthUser>> allUsers() async {
    final Database db = await _database();
    final List<Map<String, Object?>> rows = await db.query('users');
    return rows.map(AuthUser.fromMap).toList();
  }

  @override
  Future<AuthUser?> findByPhone(String phone) async {
    final Database db = await _database();
    final List<Map<String, Object?>> rows = await db.query(
      'users',
      where: 'phone = ?',
      whereArgs: <Object?>[phone],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AuthUser.fromMap(rows.first);
  }

  @override
  Future<AuthUser?> findById(String id) async {
    final Database db = await _database();
    final List<Map<String, Object?>> rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AuthUser.fromMap(rows.first);
  }

  @override
  Future<void> insertUser(AuthUser user) async {
    final Database db = await _database();
    await db.insert(
      'users',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  @override
  Future<void> updateUser(AuthUser user) async {
    final Database db = await _database();
    await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: <Object?>[user.id],
    );
  }

  @override
  Future<void> clear() async {
    final Database db = await _database();
    await db.delete('users');
  }
}

/// Berkas JSON lokal untuk desktop (Linux/macOS/Windows).
class JsonFileAuthDatabase implements AuthDatabase {
  File? _file;
  List<AuthUser> _cache = <AuthUser>[];

  Future<File> _dataFile() async {
    if (_file != null) return _file!;
    final String home =
        Platform.environment['HOME'] ??
        Platform.environment['USERPROFILE'] ??
        Directory.current.path;
    final Directory dir = Directory(
      p.join(home, '.local', 'share', 'pijat_kita'),
    );
    if (!dir.existsSync()) dir.createSync(recursive: true);
    _file = File(p.join(dir.path, 'auth_users.json'));
    return _file!;
  }

  @override
  Future<void> init() async {
    final File f = await _dataFile();
    if (!f.existsSync()) {
      _cache = <AuthUser>[];
      return;
    }
    final String raw = await f.readAsString();
    if (raw.trim().isEmpty) {
      _cache = <AuthUser>[];
      return;
    }
    final List<Object?> decoded = jsonDecode(raw) as List<Object?>;
    _cache = decoded
        .map((Object? e) => AuthUser.fromMap(e! as Map<String, Object?>))
        .toList();
  }

  Future<void> _flush() async {
    final File f = await _dataFile();
    await f.writeAsString(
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
