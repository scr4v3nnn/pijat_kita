import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/app_role.dart';
import '../customer_store.dart';
import 'auth_database.dart';
import 'auth_user.dart';
import 'password_hasher.dart';

enum AuthStatus { signedOut, signedIn }

/// Path beranda sesuai peran.
String homePathForRole(AppRole role) =>
    role == AppRole.mitra ? '/mitra' : '/beranda';

/// Kolom form yang terkait sebuah kegagalan auth (untuk menaruh pesan error).
enum AuthField { name, phone, org, password, general }

class AuthError {
  const AuthError(this.message, {this.field = AuthField.general});

  final String message;
  final AuthField field;
}

/// State auth aplikasi: daftar akun di database, sesi aktif, login/daftar/keluar.
///
/// Sesi disimpan di `shared_preferences` (localStorage di web) sehingga
/// pengguna tetap masuk walau halaman di-refresh.
class AuthStore extends ChangeNotifier {
  AuthStore({AuthDatabase? database, this.seedDemoAccounts = true})
    : _database = database ?? createAuthDatabase();

  static const String _sessionKey = 'pk_session_user_id';

  static AuthStore _instance = AuthStore();

  static AuthStore get instance => _instance;

  @visibleForTesting
  static void setInstanceForTesting(AuthStore store) => _instance = store;

  /// Mulai dari instance baru (dipakai test yang butuh database bersih).
  @visibleForTesting
  static AuthStore resetForTesting({bool seedDemoAccounts = false}) {
    _instance = AuthStore(
      database: MemoryAuthDatabase(),
      seedDemoAccounts: seedDemoAccounts,
    );
    return _instance;
  }

  final AuthDatabase _database;
  final bool seedDemoAccounts;

  AuthStatus _status = AuthStatus.signedOut;
  AuthUser? _user;
  bool _initialized = false;

  AuthStatus get status => _status;
  AuthUser? get user => _user;
  bool get isSignedIn => _status == AuthStatus.signedIn && _user != null;
  bool get initialized => _initialized;
  AppRole get role => _user?.role ?? AppRole.pelanggan;

  /// Tujuan setelah login sesuai peran.
  String get homePath => homePathForRole(role);

  /// Akun demo supaya presentasi bisa langsung masuk tanpa daftar.
  static const List<
    ({
      String id,
      String name,
      String phone,
      AppRole role,
      String password,
      String org,
    })
  >
  _demoSeeds =
      <
        ({
          String id,
          String name,
          String phone,
          AppRole role,
          String password,
          String org,
        })
      >[
        (
          id: 'demo_pelanggan',
          name: 'Budi Santoso',
          phone: demoPelangganPhone,
          role: AppRole.pelanggan,
          password: demoPelangganPassword,
          org: '',
        ),
        (
          id: 'demo_mitra',
          name: 'Slamet Riyadi',
          phone: demoMitraPhone,
          role: AppRole.mitra,
          password: demoMitraPassword,
          org: 'PijatKita Nusantara',
        ),
      ];

  static final DateTime _seedDate = DateTime.utc(2026, 1, 1);

  /// Kredensial akun demo (untuk ditampilkan di layar Masuk).
  static const String demoPelangganPhone = '081234567890';
  static const String demoPelangganPassword = 'pelanggan123';
  static const String demoMitraPhone = '081298765432';
  static const String demoMitraPassword = 'mitra12345';

  /// Muat database, isi akun demo bila kosong, pulihkan sesi tersimpan.
  Future<void> init() async {
    if (_initialized) return;
    await _database.init();

    if (seedDemoAccounts && (await _database.allUsers()).isEmpty) {
      for (final seed in _demoSeeds) {
        final String salt = PasswordHasher.generateSalt();
        await _database.insertUser(
          AuthUser(
            id: seed.id,
            name: seed.name,
            phone: seed.phone,
            role: seed.role,
            orgName: seed.org,
            passwordHash: PasswordHasher.hash(seed.password, salt),
            salt: salt,
            createdAt: _seedDate,
          ),
        );
      }
    }

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? savedId = prefs.getString(_sessionKey);
    if (savedId != null) {
      final AuthUser? saved = await _database.findById(savedId);
      if (saved != null) {
        _user = saved;
        _status = AuthStatus.signedIn;
      } else {
        await prefs.remove(_sessionKey);
      }
    }
    _initialized = true;
    notifyListeners();
  }

  Future<void> _openSession(AuthUser user) async {
    _user = user;
    _status = AuthStatus.signedIn;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, user.id);
    await _syncCustomerAccount(user);
    notifyListeners();
  }

  /// Samakan profil CustomerStore dengan akun yang baru masuk supaya sapaan
  /// Beranda memakai nama asli pengguna.
  Future<void> _syncCustomerAccount(AuthUser user) async {
    if (user.role != AppRole.pelanggan) return;
    try {
      final CustomerStore store = CustomerStore.instance;
      await store.ensureLoaded();
      if (store.account.name == user.name &&
          store.account.phone == user.phone) {
        return;
      }
      await store.updateAccount(
        name: user.name,
        phone: user.phone,
        email: store.account.email,
      );
    } catch (_) {
      // Sinkronisasi profil bersifat opsional; jangan gagalkan proses masuk.
    }
  }

  /// Daftar akun baru lalu langsung masuk. Mengembalikan error atau `null`.
  Future<AuthError?> register({
    required String name,
    required String phone,
    required String password,
    required AppRole role,
    String orgName = '',
  }) async {
    final String cleanName = name.trim();
    final String phoneKey = normalizePhone(phone);
    final String cleanOrg = orgName.trim();

    if (cleanName.length < 3) {
      return const AuthError(
        'Nama lengkap minimal 3 karakter.',
        field: AuthField.name,
      );
    }
    if (!isValidPhone(phoneKey)) {
      return const AuthError(
        'Nomor handphone tidak valid. Gunakan format 08xx-xxxx-xxxx.',
        field: AuthField.phone,
      );
    }
    if (role.needsOrganization && cleanOrg.isEmpty) {
      return const AuthError(
        'Nama organisasi wajib diisi untuk akun mitra.',
        field: AuthField.org,
      );
    }
    if (password.length < 8) {
      return const AuthError(
        'Kata sandi minimal 8 karakter.',
        field: AuthField.password,
      );
    }

    final AuthUser? existing = await _database.findByPhone(phoneKey);
    if (existing != null) {
      final String asRole = existing.role == AppRole.mitra
          ? 'Mitra'
          : 'Pelanggan';
      return AuthError(
        'Nomor HP sudah terdaftar sebagai akun $asRole. Silakan masuk.',
        field: AuthField.phone,
      );
    }

    final String salt = PasswordHasher.generateSalt();
    final AuthUser user = AuthUser(
      id: 'user_${DateTime.now().microsecondsSinceEpoch}',
      name: cleanName,
      phone: phoneKey,
      role: role,
      orgName: cleanOrg,
      passwordHash: PasswordHasher.hash(password, salt),
      salt: salt,
      createdAt: DateTime.now(),
    );
    await _database.insertUser(user);
    await _openSession(user);
    return null;
  }

  /// Masuk dengan nomor HP + kata sandi. Mengembalikan error atau `null`.
  Future<AuthError?> login({
    required String phone,
    required String password,
  }) async {
    final String phoneKey = normalizePhone(phone);
    if (!isValidPhone(phoneKey)) {
      return const AuthError(
        'Nomor handphone tidak valid. Gunakan format 08xx-xxxx-xxxx.',
        field: AuthField.phone,
      );
    }
    final AuthUser? user = await _database.findByPhone(phoneKey);
    if (user == null) {
      return const AuthError(
        'Nomor HP belum terdaftar. Daftar dulu untuk membuat akun.',
        field: AuthField.phone,
      );
    }
    if (!PasswordHasher.verify(password, user.salt, user.passwordHash)) {
      return const AuthError(
        'Kata sandi salah. Periksa lagi atau atur ulang kata sandi.',
        field: AuthField.password,
      );
    }
    await _openSession(user);
    return null;
  }

  /// Atur ulang kata sandi lokal (pengganti OTP pada prototipe).
  Future<AuthError?> resetPassword({
    required String phone,
    required String newPassword,
  }) async {
    final String phoneKey = normalizePhone(phone);
    if (!isValidPhone(phoneKey)) {
      return const AuthError(
        'Nomor handphone tidak valid. Gunakan format 08xx-xxxx-xxxx.',
        field: AuthField.phone,
      );
    }
    if (newPassword.length < 8) {
      return const AuthError(
        'Kata sandi baru minimal 8 karakter.',
        field: AuthField.password,
      );
    }
    final AuthUser? user = await _database.findByPhone(phoneKey);
    if (user == null) {
      return const AuthError(
        'Nomor HP belum terdaftar. Periksa kembali nomornya.',
        field: AuthField.phone,
      );
    }
    final String salt = PasswordHasher.generateSalt();
    await _database.updateUser(
      user.copyWith(
        salt: salt,
        passwordHash: PasswordHasher.hash(newPassword, salt),
      ),
    );
    return null;
  }

  Future<void> logout() async {
    _user = null;
    _status = AuthStatus.signedOut;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    notifyListeners();
  }

  /// Jumlah akun terdaftar (dipakai test / layar info).
  Future<int> userCount() async => (await _database.allUsers()).length;
}
