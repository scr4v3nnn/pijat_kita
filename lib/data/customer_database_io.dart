import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/customer_models.dart';
import 'customer_database.dart';

/// Membuat backend database untuk platform IO (Android, iOS, Desktop, Test).
CustomerDatabaseBackend createCustomerDatabaseBackend() {
  // Saat berjalan di `flutter test`, pakai penyimpanan memori agar terisolasi.
  if (Platform.environment.containsKey('FLUTTER_TEST')) {
    return MemoryCustomerDatabase();
  }
  if (Platform.isAndroid || Platform.isIOS) {
    return SqfliteCustomerDatabase();
  }
  return FileJsonCustomerDatabase();
}

/// Implementasi SQLite native (`sqflite`) untuk Android & iOS.
class SqfliteCustomerDatabase implements CustomerDatabaseBackend {
  static const String _dbName = 'pijat_kita_customer.db';
  static const int _dbVersion = 1;

  Database? _db;

  Future<Database> _database() async {
    if (_db != null) return _db!;
    final String databasesPath = await getDatabasesPath();
    final String dbPath = p.join(databasesPath, _dbName);
    _db = await openDatabase(
      dbPath,
      version: _dbVersion,
      onConfigure: (Database db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
    return _db!;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE customer_accounts (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        phone TEXT NOT NULL,
        email TEXT NOT NULL,
        verified INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE saved_addresses (
        id TEXT PRIMARY KEY,
        label TEXT NOT NULL,
        address_short TEXT NOT NULL,
        address_full TEXT NOT NULL,
        note TEXT NOT NULL,
        is_primary INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE customer_orders (
        id TEXT PRIMARY KEY,
        order_code TEXT NOT NULL,
        service_id TEXT NOT NULL,
        service_name TEXT NOT NULL,
        duration_minutes INTEGER NOT NULL,
        price INTEGER NOT NULL,
        transport_fee INTEGER NOT NULL DEFAULT 0,
        preference_id TEXT NOT NULL,
        preference_title TEXT NOT NULL,
        is_now INTEGER NOT NULL DEFAULT 1,
        schedule_day TEXT NOT NULL,
        schedule_date TEXT NOT NULL,
        schedule_time TEXT NOT NULL,
        address_label TEXT NOT NULL,
        address_short TEXT NOT NULL,
        address_full TEXT NOT NULL,
        address_note TEXT NOT NULL,
        payment_id TEXT NOT NULL,
        payment_title TEXT NOT NULL,
        payment_channel TEXT,
        therapist_name TEXT NOT NULL,
        therapist_rating REAL NOT NULL,
        therapist_certification TEXT NOT NULL,
        companion_name TEXT NOT NULL,
        plate TEXT NOT NULL,
        pin TEXT NOT NULL,
        eta_minutes INTEGER NOT NULL,
        notes TEXT NOT NULL DEFAULT '',
        status TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE order_reviews (
        id TEXT PRIMARY KEY,
        order_id TEXT NOT NULL UNIQUE,
        therapist_name TEXT NOT NULL,
        rating INTEGER NOT NULL,
        liked_tags_json TEXT NOT NULL,
        comment TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (order_id) REFERENCES customer_orders(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE customer_notifications (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        category TEXT NOT NULL,
        is_read INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE customer_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  @override
  Future<void> init() async {
    await _database();
  }

  @override
  Future<CustomerAccount?> getAccount() async {
    final Database db = await _database();
    final List<Map<String, Object?>> rows = await db.query(
      'customer_accounts',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return CustomerAccount.fromMap(rows.first);
  }

  @override
  Future<void> saveAccount(CustomerAccount account) async {
    final Database db = await _database();
    await db.insert(
      'customer_accounts',
      account.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<List<SavedAddress>> getAddresses() async {
    final Database db = await _database();
    final List<Map<String, Object?>> rows = await db.query(
      'saved_addresses',
      orderBy: 'is_primary DESC, label ASC',
    );
    return rows.map(SavedAddress.fromMap).toList();
  }

  @override
  Future<void> upsertAddress(SavedAddress address) async {
    final Database db = await _database();
    await db.transaction((Transaction txn) async {
      if (address.isPrimary) {
        await txn.update('saved_addresses', <String, Object?>{'is_primary': 0});
      }
      await txn.insert(
        'saved_addresses',
        address.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  @override
  Future<void> deleteAddress(String id) async {
    final Database db = await _database();
    await db.transaction((Transaction txn) async {
      await txn.delete(
        'saved_addresses',
        where: 'id = ?',
        whereArgs: <Object?>[id],
      );
      final List<Map<String, Object?>> remaining = await txn.query(
        'saved_addresses',
        orderBy: 'is_primary DESC',
      );
      if (remaining.isNotEmpty &&
          (remaining.first['is_primary'] as int? ?? 0) == 0) {
        await txn.update(
          'saved_addresses',
          <String, Object?>{'is_primary': 1},
          where: 'id = ?',
          whereArgs: <Object?>[remaining.first['id']],
        );
      }
    });
  }

  @override
  Future<void> setPrimaryAddress(String id) async {
    final Database db = await _database();
    await db.transaction((Transaction txn) async {
      await txn.update('saved_addresses', <String, Object?>{'is_primary': 0});
      await txn.update(
        'saved_addresses',
        <String, Object?>{'is_primary': 1},
        where: 'id = ?',
        whereArgs: <Object?>[id],
      );
    });
  }

  @override
  Future<List<CustomerOrder>> getOrders() async {
    final Database db = await _database();
    final List<Map<String, Object?>> orderRows = await db.query(
      'customer_orders',
      orderBy: 'created_at DESC',
    );
    final List<Map<String, Object?>> reviewRows = await db.query(
      'order_reviews',
    );
    final Map<String, OrderReview> reviewMap = <String, OrderReview>{
      for (final Map<String, Object?> r in reviewRows)
        r['order_id'] as String: OrderReview.fromMap(r),
    };
    return orderRows
        .map(
          (Map<String, Object?> row) =>
              CustomerOrder.fromMap(row, review: reviewMap[row['id']]),
        )
        .toList();
  }

  @override
  Future<void> upsertOrder(CustomerOrder order) async {
    final Database db = await _database();
    await db.insert(
      'customer_orders',
      order.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    final Database db = await _database();
    await db.update(
      'customer_orders',
      <String, Object?>{
        'status': status.code,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: <Object?>[orderId],
    );
  }

  @override
  Future<List<OrderReview>> getReviews() async {
    final Database db = await _database();
    final List<Map<String, Object?>> rows = await db.query(
      'order_reviews',
      orderBy: 'created_at DESC',
    );
    return rows.map(OrderReview.fromMap).toList();
  }

  @override
  Future<void> saveReview(OrderReview review) async {
    final Database db = await _database();
    await db.insert(
      'order_reviews',
      review.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<List<CustomerNotification>> getNotifications() async {
    final Database db = await _database();
    final List<Map<String, Object?>> rows = await db.query(
      'customer_notifications',
      orderBy: 'created_at DESC',
    );
    return rows.map(CustomerNotification.fromMap).toList();
  }

  @override
  Future<void> insertNotification(CustomerNotification notification) async {
    final Database db = await _database();
    await db.insert(
      'customer_notifications',
      notification.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> markNotificationRead(String id) async {
    final Database db = await _database();
    await db.update(
      'customer_notifications',
      <String, Object?>{'is_read': 1},
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  @override
  Future<void> markAllNotificationsRead() async {
    final Database db = await _database();
    await db.update('customer_notifications', <String, Object?>{'is_read': 1});
  }

  @override
  Future<CustomerSettings> getSettings() async {
    final Database db = await _database();
    final List<Map<String, Object?>> rows = await db.query('customer_settings');
    final Map<String, String> kv = <String, String>{
      for (final Map<String, Object?> row in rows)
        row['key'] as String: row['value'] as String,
    };
    return CustomerSettings.fromKeyValues(kv);
  }

  @override
  Future<void> saveSettings(CustomerSettings settings) async {
    final Database db = await _database();
    final Map<String, String> kv = settings.toKeyValues();
    await db.transaction((Transaction txn) async {
      for (final MapEntry<String, String> entry in kv.entries) {
        await txn.insert('customer_settings', <String, Object?>{
          'key': entry.key,
          'value': entry.value,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

  @override
  Future<void> clearAll() async {
    final Database db = await _database();
    await db.transaction((Transaction txn) async {
      await txn.delete('order_reviews');
      await txn.delete('customer_orders');
      await txn.delete('saved_addresses');
      await txn.delete('customer_notifications');
      await txn.delete('customer_settings');
      await txn.delete('customer_accounts');
    });
  }
}

/// Penyimpanan berkas JSON persisten untuk Desktop (Windows/Linux/macOS)
/// tanpa memerlukan plugin native tambahan atau Developer Mode symlink.
class FileJsonCustomerDatabase extends MemoryCustomerDatabase {
  File? _file;

  File _resolveFile() {
    if (_file != null) return _file!;
    final String baseDir =
        Platform.environment['LOCALAPPDATA'] ??
        Platform.environment['HOME'] ??
        Directory.systemTemp.path;
    final Directory dir = Directory(p.join(baseDir, 'pijat_kita'));
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    _file = File(p.join(dir.path, 'customer_db.json'));
    return _file!;
  }

  Future<void> _persist() async {
    try {
      final CustomerAccount? account = await super.getAccount();
      final List<SavedAddress> addresses = await super.getAddresses();
      final List<CustomerOrder> orders = await super.getOrders();
      final List<OrderReview> reviews = await super.getReviews();
      final List<CustomerNotification> notifications = await super
          .getNotifications();
      final CustomerSettings settings = await super.getSettings();

      final Map<String, Object?> payload = <String, Object?>{
        'account': account?.toMap(),
        'addresses': addresses.map((SavedAddress a) => a.toMap()).toList(),
        'orders': orders.map((CustomerOrder o) => o.toMap()).toList(),
        'reviews': reviews.map((OrderReview r) => r.toMap()).toList(),
        'notifications': notifications
            .map((CustomerNotification n) => n.toMap())
            .toList(),
        'settings': settings.toKeyValues(),
      };
      await _resolveFile().writeAsString(jsonEncode(payload));
    } catch (_) {
      // Tetap lanjut dengan data memori bila direktori read-only.
    }
  }

  @override
  Future<void> init() async {
    try {
      final File file = _resolveFile();
      if (!file.existsSync()) return;
      final String raw = await file.readAsString();
      if (raw.trim().isEmpty) return;
      final Map<String, dynamic> decoded =
          jsonDecode(raw) as Map<String, dynamic>;

      if (decoded['account'] is Map<String, dynamic>) {
        await super.saveAccount(
          CustomerAccount.fromMap(decoded['account'] as Map<String, Object?>),
        );
      }
      if (decoded['addresses'] is List<dynamic>) {
        for (final dynamic item in decoded['addresses'] as List<dynamic>) {
          await super.upsertAddress(
            SavedAddress.fromMap(item as Map<String, Object?>),
          );
        }
      }
      if (decoded['orders'] is List<dynamic>) {
        for (final dynamic item in decoded['orders'] as List<dynamic>) {
          await super.upsertOrder(
            CustomerOrder.fromMap(item as Map<String, Object?>),
          );
        }
      }
      if (decoded['reviews'] is List<dynamic>) {
        for (final dynamic item in decoded['reviews'] as List<dynamic>) {
          await super.saveReview(
            OrderReview.fromMap(item as Map<String, Object?>),
          );
        }
      }
      if (decoded['notifications'] is List<dynamic>) {
        for (final dynamic item in decoded['notifications'] as List<dynamic>) {
          await super.insertNotification(
            CustomerNotification.fromMap(item as Map<String, Object?>),
          );
        }
      }
      if (decoded['settings'] is Map<String, dynamic>) {
        final Map<String, String> kv =
            (decoded['settings'] as Map<String, dynamic>).map(
              (String k, dynamic v) =>
                  MapEntry<String, String>(k, v.toString()),
            );
        await super.saveSettings(CustomerSettings.fromKeyValues(kv));
      }
    } catch (_) {
      // Abaikan berkas rusak dan gunakan state bersih.
    }
  }

  @override
  Future<void> saveAccount(CustomerAccount account) async {
    await super.saveAccount(account);
    await _persist();
  }

  @override
  Future<void> upsertAddress(SavedAddress address) async {
    await super.upsertAddress(address);
    await _persist();
  }

  @override
  Future<void> deleteAddress(String id) async {
    await super.deleteAddress(id);
    await _persist();
  }

  @override
  Future<void> setPrimaryAddress(String id) async {
    await super.setPrimaryAddress(id);
    await _persist();
  }

  @override
  Future<void> upsertOrder(CustomerOrder order) async {
    await super.upsertOrder(order);
    await _persist();
  }

  @override
  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    await super.updateOrderStatus(orderId, status);
    await _persist();
  }

  @override
  Future<void> saveReview(OrderReview review) async {
    await super.saveReview(review);
    await _persist();
  }

  @override
  Future<void> insertNotification(CustomerNotification notification) async {
    await super.insertNotification(notification);
    await _persist();
  }

  @override
  Future<void> markNotificationRead(String id) async {
    await super.markNotificationRead(id);
    await _persist();
  }

  @override
  Future<void> markAllNotificationsRead() async {
    await super.markAllNotificationsRead();
    await _persist();
  }

  @override
  Future<void> saveSettings(CustomerSettings settings) async {
    await super.saveSettings(settings);
    await _persist();
  }

  @override
  Future<void> clearAll() async {
    await super.clearAll();
    await _persist();
  }
}
