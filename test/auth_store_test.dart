import 'package:flutter_test/flutter_test.dart';
import 'package:pijat_kita/data/auth/auth_database.dart';
import 'package:pijat_kita/data/auth/auth_store.dart';
import 'package:pijat_kita/data/auth/auth_user.dart';
import 'package:pijat_kita/data/auth/password_hasher.dart';
import 'package:pijat_kita/models/app_role.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('normalisasi nomor HP', () {
    test('format Indonesia beragam diarahkan ke bentuk kanonik', () {
      expect(normalizePhone('081234567890'), '081234567890');
      expect(normalizePhone('+62 812-3456-7890'), '081234567890');
      expect(normalizePhone('6281234567890'), '081234567890');
      expect(normalizePhone('81234567890'), '081234567890');
      expect(normalizePhone('0812 3456 7890'), '081234567890');
    });

    test('validasi panjang & awalan', () {
      expect(isValidPhone('081234567890'), isTrue);
      expect(isValidPhone('0812345'), isFalse);
      expect(isValidPhone('12345678901'), isFalse);
      expect(isValidPhone(''), isFalse);
    });
  });

  group('hashing kata sandi', () {
    test('sandi tidak disimpan apa adanya dan salt berbeda → hash berbeda', () {
      final String saltA = PasswordHasher.generateSalt();
      final String saltB = PasswordHasher.generateSalt();
      final String hashA = PasswordHasher.hash('rahasia123', saltA);

      expect(saltA, isNot(saltB));
      expect(hashA, isNot('rahasia123'));
      expect(hashA, isNot(PasswordHasher.hash('rahasia123', saltB)));
      expect(PasswordHasher.verify('rahasia123', saltA, hashA), isTrue);
      expect(PasswordHasher.verify('rahasia124', saltA, hashA), isFalse);
    });
  });

  group('AuthStore', () {
    late AuthStore store;
    late MemoryAuthDatabase db;

    setUp(() async {
      db = MemoryAuthDatabase();
      store = AuthStore(database: db, seedDemoAccounts: true);
      await store.init();
    });

    test('akun demo tersedia setelah init', () async {
      expect(await store.userCount(), 2);

      final AuthError? error = await store.login(
        phone: AuthStore.demoPelangganPhone,
        password: AuthStore.demoPelangganPassword,
      );
      expect(error, isNull);
      expect(store.isSignedIn, isTrue);
      expect(store.user?.role, AppRole.pelanggan);
    });

    test('akun demo mitra masuk dengan role mitra', () async {
      final AuthError? error = await store.login(
        phone: AuthStore.demoMitraPhone,
        password: AuthStore.demoMitraPassword,
      );
      expect(error, isNull);
      expect(store.role, AppRole.mitra);
      expect(store.homePath, '/mitra');
    });

    test('daftar baru menyimpan user + langsung masuk', () async {
      final AuthError? error = await store.register(
        name: 'Siti Aminah',
        phone: '+62 812-9999-8877',
        password: 'rahasia123',
        role: AppRole.pelanggan,
      );
      expect(error, isNull);
      expect(store.isSignedIn, isTrue);
      expect(store.user?.phone, '081299998877');
      expect(await store.userCount(), 3);

      final AuthUser? saved = await db.findByPhone('081299998877');
      expect(saved, isNotNull);
      expect(saved!.passwordHash, isNot('rahasia123'));
    });

    test('daftar dengan nomor terdaftar ditolak', () async {
      final AuthError? error = await store.register(
        name: 'Budi Lain',
        phone: AuthStore.demoPelangganPhone,
        password: 'rahasia123',
        role: AppRole.pelanggan,
      );
      expect(error, isNotNull);
      expect(error!.field, AuthField.phone);
      expect(error.message, contains('sudah terdaftar'));
      expect(await store.userCount(), 2);
    });

    test('mitra wajib punya nama organisasi', () async {
      final AuthError? error = await store.register(
        name: 'Rizky',
        phone: '081200001111',
        password: 'rahasia123',
        role: AppRole.mitra,
      );
      expect(error, isNotNull);
      expect(error!.field, AuthField.org);
    });

    test('login sandi salah tidak mengubah status', () async {
      final AuthError? error = await store.login(
        phone: AuthStore.demoPelangganPhone,
        password: 'salahsandi',
      );
      expect(error, isNotNull);
      expect(error!.field, AuthField.password);
      expect(store.isSignedIn, isFalse);
    });

    test('login nomor belum terdaftar ditolak', () async {
      final AuthError? error = await store.login(
        phone: '081100002222',
        password: 'rahasia123',
      );
      expect(error, isNotNull);
      expect(error!.field, AuthField.phone);
      expect(error.message, contains('belum terdaftar'));
    });

    test('atur ulang kata sandi mengganti hash lama', () async {
      final AuthUser? before = await db.findByPhone(
        AuthStore.demoPelangganPhone,
      );

      final AuthError? error = await store.resetPassword(
        phone: AuthStore.demoPelangganPhone,
        newPassword: 'sandibaru123',
      );
      expect(error, isNull);

      final AuthUser? after = await db.findByPhone(
        AuthStore.demoPelangganPhone,
      );
      expect(after!.passwordHash, isNot(before!.passwordHash));
      expect(after.salt, isNot(before.salt));

      // Sandi lama gagal, sandi baru berhasil.
      expect(
        await store.login(
          phone: AuthStore.demoPelangganPhone,
          password: AuthStore.demoPelangganPassword,
        ),
        isNotNull,
      );
      expect(
        await store.login(
          phone: AuthStore.demoPelangganPhone,
          password: 'sandibaru123',
        ),
        isNull,
      );
    });

    test('atur ulang untuk nomor belum terdaftar ditolak', () async {
      final AuthError? error = await store.resetPassword(
        phone: '081100002222',
        newPassword: 'sandibaru123',
      );
      expect(error, isNotNull);
      expect(error!.field, AuthField.phone);
    });

    test(
      'sesi bertahan setelah init ulang dengan database yang sama',
      () async {
        await store.login(
          phone: AuthStore.demoPelangganPhone,
          password: AuthStore.demoPelangganPassword,
        );

        final AuthStore restarted = AuthStore(
          database: db,
          seedDemoAccounts: true,
        );
        await restarted.init();
        expect(restarted.isSignedIn, isTrue);
        expect(restarted.user?.name, 'Budi Santoso');
      },
    );

    test('logout menghapus sesi tersimpan', () async {
      await store.login(
        phone: AuthStore.demoPelangganPhone,
        password: AuthStore.demoPelangganPassword,
      );
      await store.logout();
      expect(store.isSignedIn, isFalse);

      final AuthStore restarted = AuthStore(
        database: db,
        seedDemoAccounts: true,
      );
      await restarted.init();
      expect(restarted.isSignedIn, isFalse);
    });

    test('database kosong tanpa seed tidak punya akun demo', () async {
      final AuthStore empty = AuthStore(
        database: MemoryAuthDatabase(),
        seedDemoAccounts: false,
      );
      await empty.init();
      expect(await empty.userCount(), 0);
      expect(
        await empty.login(
          phone: AuthStore.demoPelangganPhone,
          password: AuthStore.demoPelangganPassword,
        ),
        isNotNull,
      );
    });
  });
}
