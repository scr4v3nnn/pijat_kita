import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pijat_kita/app.dart';
import 'package:pijat_kita/data/auth/auth_database.dart';
import 'package:pijat_kita/data/auth/auth_store.dart';
import 'package:pijat_kita/data/customer_store.dart';
import 'package:pijat_kita/data/therapist_store.dart';
import 'package:pijat_kita/models/booking.dart';
import 'package:pijat_kita/models/customer_models.dart';
import 'package:pijat_kita/router/app_router.dart';
import 'package:pijat_kita/screens/customer/jadwal_screen.dart';
import 'package:pijat_kita/screens/customer/ulasan_screen.dart';
import 'package:pijat_kita/screens/login_screen.dart';
import 'package:pijat_kita/screens/register_screen.dart';
import 'package:pijat_kita/screens/role_select_screen.dart';
import 'package:pijat_kita/screens/therapist/t_layanan_berlangsung_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _loadAppFonts() async {
  final FontLoader loader = FontLoader('PlusJakartaSans');
  for (final String weight in <String>[
    'Regular',
    'Medium',
    'SemiBold',
    'Bold',
    'ExtraBold',
  ]) {
    loader.addFont(rootBundle.load('assets/fonts/PlusJakartaSans-$weight.ttf'));
  }
  await loader.load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(_loadAppFonts);

  /// Pasang aplikasi dengan database auth bersih + penyimpanan sesi dicuci.
  ///
  /// [signedIn] langsung memasukkan akun demo (Budi Santoso / Slamet Riyadi)
  /// lewat AuthStore, sedangkan tes alur UI masuk lewat form.
  Future<AuthStore> pumpApp(
    WidgetTester tester, {
    bool signedIn = false,
    bool mitra = false,
    bool seedDemo = true,
  }) async {
    tester.view.physicalSize = const Size(1170, 2532); // iPhone 390x844 @3x
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues(<String, Object>{});
    await CustomerStore.resetForTesting();
    final AuthStore auth = AuthStore.resetForTesting(
      seedDemoAccounts: seedDemo,
    );
    await auth.init();

    if (signedIn) {
      final AuthError? error = await auth.login(
        phone: mitra ? AuthStore.demoMitraPhone : AuthStore.demoPelangganPhone,
        password: mitra
            ? AuthStore.demoMitraPassword
            : AuthStore.demoPelangganPassword,
      );
      expect(error, isNull, reason: 'login akun demo gagal');
    }

    TherapistStore.resetForTesting();
    await TherapistStore.instance.ensureLoaded();

    await tester.pumpWidget(const PijatKitaApp());
    await tester.pumpAndSettle();
    return auth;
  }

  // -------------------------------------------------------------------------
  // Onboarding & auth
  // -------------------------------------------------------------------------

  testWidgets('Splash menampilkan brand dan tombol Mulai', (tester) async {
    await pumpApp(tester);

    expect(find.text('Mulai'), findsOneWidget);
    expect(find.text('Ramah Screen Reader'), findsOneWidget);
    expect(find.text('Terverifikasi Organisasi'), findsOneWidget);
    expect(find.text('AKSESIBILITAS TERUJI'), findsOneWidget);
  });

  testWidgets('Splash → Pilih Peran hanya menawarkan Pelanggan & Mitra', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();

    expect(find.byType(RoleSelectScreen), findsOneWidget);
    expect(find.text('Pilih Peran Anda'), findsOneWidget);
    expect(find.text('Saya Pelanggan'), findsOneWidget);
    expect(find.text('Saya Mitra'), findsOneWidget);
    // Peran terapis & pengelola sudah digabung ke Mitra.
    expect(find.text('Saya Terapis'), findsNothing);
    expect(find.text('Saya Pengelola'), findsNothing);
  });

  testWidgets('Pilih Mitra → Lanjutkan membawa peran Mitra ke layar Masuk', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Saya Mitra'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lanjutkan'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Masuk Akun'), findsOneWidget);
    expect(find.text('Mitra'), findsOneWidget);
  });

  testWidgets('Masuk menampilkan pesan error saat field kosong', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lanjutkan'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Nomor handphone wajib diisi.'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);
  });

  testWidgets('Daftar Sekarang membuka layar Daftar Akun', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lanjutkan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daftar Sekarang'));
    await tester.pumpAndSettle();

    expect(find.byType(RegisterScreen), findsOneWidget);
    expect(find.text('Buat Akun Baru'), findsOneWidget);
    // Peran Pelanggan tidak meminta nama organisasi.
    expect(find.text('Nama Organisasi / Komunitas'), findsNothing);
  });

  testWidgets('Daftar sebagai Mitra meminta nama organisasi', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saya Mitra'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lanjutkan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daftar Sekarang'));
    await tester.pumpAndSettle();

    expect(find.text('Buat Akun Baru'), findsOneWidget);
    expect(find.text('Nama Organisasi / Komunitas'), findsOneWidget);

    // Validasi: tanpa isian, semua error wajib muncul.
    await tester.ensureVisible(find.text('Daftar Sekarang'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daftar Sekarang'));
    await tester.pumpAndSettle();
    expect(find.text('Nama lengkap wajib diisi.'), findsOneWidget);
    expect(
      find.text('Nama organisasi wajib diisi untuk akun mitra.'),
      findsOneWidget,
    );
    expect(
      find.text('Anda harus menyetujui syarat & ketentuan.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'Daftar (Pelanggan) sukses → tersimpan & langsung masuk Beranda',
    (tester) async {
      final AuthStore auth = await pumpApp(tester);

      await tester.tap(find.text('Mulai'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lanjutkan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Daftar Sekarang'));
      await tester.pumpAndSettle();

      final Finder fields = find.byType(TextField);
      expect(fields, findsNWidgets(4)); // nama, hp, sandi, konfirmasi
      await tester.enterText(fields.at(0), 'Siti Aminah');
      await tester.enterText(fields.at(1), '81299988877');
      await tester.enterText(fields.at(2), 'rahasia123');
      await tester.enterText(fields.at(3), 'rahasia123');

      await tester.tap(find.byType(Checkbox));
      await tester.pump();

      await tester.ensureVisible(find.text('Daftar Sekarang'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Daftar Sekarang'));
      await tester.pumpAndSettle();

      // Akun baru langsung punya sesi dan mendarat di Beranda pelanggan.
      expect(auth.isSignedIn, isTrue);
      expect(auth.user?.name, 'Siti Aminah');
      expect(auth.user?.phone, '081299988877');
      expect(find.text('Halo, Siti Aminah'), findsOneWidget);
      expect(
        find.text('Akun berhasil dibuat. Selamat datang, Siti!'),
        findsOneWidget,
      );
      expect(await auth.userCount(), 3); // 2 akun demo + Siti
    },
  );

  testWidgets('Daftar dengan nomor yang sudah terdaftar ditolak', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lanjutkan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daftar Sekarang'));
    await tester.pumpAndSettle();

    final Finder fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Budi Lain');
    await tester.enterText(fields.at(1), '81234567890'); // nomor akun demo
    await tester.enterText(fields.at(2), 'rahasia123');
    await tester.enterText(fields.at(3), 'rahasia123');
    await tester.tap(find.byType(Checkbox));
    await tester.pump();

    await tester.ensureVisible(find.text('Daftar Sekarang'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daftar Sekarang'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Nomor HP sudah terdaftar sebagai akun Pelanggan. Silakan masuk.',
      ),
      findsOneWidget,
    );
    expect(find.byType(RegisterScreen), findsOneWidget);
  });

  testWidgets('Daftar dengan konfirmasi sandi beda menampilkan error', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lanjutkan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daftar Sekarang'));
    await tester.pumpAndSettle();

    final Finder fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Siti Aminah');
    await tester.enterText(fields.at(1), '81299988877');
    await tester.enterText(fields.at(2), 'rahasia123');
    await tester.enterText(fields.at(3), 'rahasia124');
    await tester.tap(find.byType(Checkbox));
    await tester.pump();

    await tester.tap(find.text('Daftar Sekarang'));
    await tester.pumpAndSettle();

    expect(find.text('Konfirmasi kata sandi tidak sama.'), findsOneWidget);
  });

  testWidgets('Masuk sebagai pelanggan → Beranda (kredensial akun demo)', (
    tester,
  ) async {
    final AuthStore auth = await pumpApp(tester);

    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lanjutkan'));
    await tester.pumpAndSettle();

    final Finder fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '81234567890');
    await tester.enterText(fields.at(1), AuthStore.demoPelangganPassword);

    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(auth.isSignedIn, isTrue);
    expect(auth.role.name, 'pelanggan');
    expect(find.text('Halo, Budi Santoso'), findsOneWidget);
    expect(find.text('Pesan Sekarang'), findsOneWidget);
    expect(find.text('Pelanggan Terverifikasi'), findsOneWidget);
  });

  testWidgets('Masuk dengan kata sandi salah ditolak', (tester) async {
    final AuthStore auth = await pumpApp(tester);

    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lanjutkan'));
    await tester.pumpAndSettle();

    final Finder fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '81234567890');
    await tester.enterText(fields.at(1), 'salahsekali');

    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(auth.isSignedIn, isFalse);
    expect(
      find.text('Kata sandi salah. Periksa lagi atau atur ulang kata sandi.'),
      findsOneWidget,
    );
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('Masuk dengan nomor belum terdaftar ditolak', (tester) async {
    final AuthStore auth = await pumpApp(tester);

    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lanjutkan'));
    await tester.pumpAndSettle();

    final Finder fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '81111111111');
    await tester.enterText(fields.at(1), 'rahasia123');

    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(auth.isSignedIn, isFalse);
    expect(
      find.text('Nomor HP belum terdaftar. Daftar dulu untuk membuat akun.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'Lupa kata sandi: atur ulang lewat dialog lalu masuk dengan sandi baru',
    (tester) async {
      await pumpApp(tester);

      await tester.tap(find.text('Mulai'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lanjutkan'));
      await tester.pumpAndSettle();

      final Finder fields = find.byType(TextField);
      await tester.enterText(fields.at(0), '81234567890');
      await tester.tap(find.text('Lupa kata sandi?'));
      await tester.pumpAndSettle();

      expect(find.text('Atur ulang kata sandi'), findsOneWidget);
      final Finder dialogFields = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      );
      // Nomor sudah terisi otomatis dari form.
      await tester.enterText(dialogFields.at(1), 'sandibaru123');
      await tester.enterText(dialogFields.at(2), 'sandibaru123');
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();

      expect(
        find.text('Kata sandi berhasil diperbarui. Silakan masuk.'),
        findsOneWidget,
      );

      // Sandi baru berlaku, sandi lama tidak.
      final Finder loginFields = find.byType(TextField);
      await tester.enterText(loginFields.at(0), '81234567890');
      await tester.enterText(loginFields.at(1), 'sandibaru123');
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();

      expect(find.text('Halo, Budi Santoso'), findsOneWidget);
    },
  );

  testWidgets('Masuk sebagai mitra → TherapistShell (Dashboard Terapis)', (
    tester,
  ) async {
    final AuthStore auth = await pumpApp(tester);

    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saya Mitra'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lanjutkan'));
    await tester.pumpAndSettle();

    final Finder fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '81298765432');
    await tester.enterText(fields.at(1), AuthStore.demoMitraPassword);
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(auth.isSignedIn, isTrue);
    expect(auth.role.name, 'mitra');
    expect(find.text('Dashboard Terapis'), findsOneWidget);
    expect(find.text('Siap Menerima\nPesanan'), findsOneWidget);
    expect(find.text('Aktif'), findsOneWidget);
  });

  testWidgets('Route guard: tanpa sesi, /mitra dialihkan ke halaman Masuk', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues(<String, Object>{});
    final AuthStore auth = AuthStore.resetForTesting(seedDemoAccounts: true);
    await auth.init();
    final GoRouter router = createAppRouter(auth);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    router.go('/mitra');
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(
      router.routerDelegate.currentConfiguration.uri.toString(),
      '/masuk?role=mitra',
    );
  });

  testWidgets('Route guard: pelanggan tidak bisa membuka /mitra', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues(<String, Object>{});
    final AuthStore auth = AuthStore.resetForTesting(seedDemoAccounts: true);
    await auth.init();
    await auth.login(
      phone: AuthStore.demoPelangganPhone,
      password: AuthStore.demoPelangganPassword,
    );
    final GoRouter router = createAppRouter(auth);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    expect(router.routerDelegate.currentConfiguration.uri.path, '/beranda');

    router.go('/mitra');
    await tester.pumpAndSettle();

    expect(router.routerDelegate.currentConfiguration.uri.path, '/beranda');
    expect(find.text('Halo, Budi Santoso'), findsOneWidget);
  });

  testWidgets('Sesi bertahan setelah aplikasi dimulai ulang (refresh)', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final MemoryAuthDatabase db = MemoryAuthDatabase();

    final AuthStore first = AuthStore(database: db, seedDemoAccounts: true);
    await first.init();
    final AuthError? error = await first.login(
      phone: AuthStore.demoPelangganPhone,
      password: AuthStore.demoPelangganPassword,
    );
    expect(error, isNull);
    expect(first.isSignedIn, isTrue);

    // "Refresh": store baru dengan database yang sama, sesi dari storage.
    final AuthStore second = AuthStore(database: db, seedDemoAccounts: true);
    await second.init();
    expect(second.isSignedIn, isTrue);
    expect(second.user?.name, 'Budi Santoso');
  });

  // -------------------------------------------------------------------------
  // Alur pelanggan
  // -------------------------------------------------------------------------

  testWidgets('Beranda → Pilih Layanan menampilkan 4 layanan', (tester) async {
    await pumpApp(tester, signedIn: true);

    await tester.ensureVisible(find.text('Pesan Sekarang'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pesan Sekarang'));
    await tester.pumpAndSettle();

    expect(find.text('Pilih Jenis Layanan'), findsOneWidget);
    expect(find.text('Pijat Relaksasi'), findsOneWidget);
    expect(find.text('Pijat Refleksi'), findsOneWidget);
    expect(find.text('Pijat Pegal Linu'), findsOneWidget);
    expect(find.text('Pijat Ibu & Bayi'), findsOneWidget);
  });

  testWidgets('Alur booking lengkap: layanan → durasi → lokasi → terapis → '
      'jadwal → konfirmasi → bayar → lacak → ulasan', (tester) async {
    await pumpApp(tester, signedIn: true);

    await tester.tap(find.text('Pesan Sekarang'));
    await tester.pumpAndSettle();

    // 1. layanan
    await tester.tap(find.text('Pijat Refleksi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lanjut ke Durasi'));
    await tester.pumpAndSettle();

    // 2. durasi
    expect(find.text('Layanan: Pijat Refleksi'), findsOneWidget);
    await tester.tap(find.text('120 Menit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lanjut ke Lokasi'));
    await tester.pumpAndSettle();

    // 3. lokasi
    expect(find.text('Tentukan Lokasi'), findsOneWidget);
    await tester.tap(find.text('Konfirmasi Lokasi'));
    await tester.pumpAndSettle();

    // 4. preferensi terapis
    expect(find.text('Preferensi Terapis'), findsOneWidget);
    await tester.tap(find.text('Terapis Perempuan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan & Lanjutkan'));
    await tester.pumpAndSettle();

    // 5. jadwal
    expect(find.textContaining('Kapan Anda Membutuhkan'), findsOneWidget);
    await tester.tap(find.text('Jadwalkan Nanti'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('16:30'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lanjut ke Konfirmasi'));
    await tester.pumpAndSettle();

    // 10. konfirmasi
    expect(find.text('Periksa Pesanan Anda'), findsOneWidget);
    expect(find.text('Pijat Refleksi (120 Menit)'), findsOneWidget);
    expect(find.text('Hari Ini, 16:30 WIB'), findsOneWidget);
    expect(find.text('Rp180.000'), findsWidgets);
    await tester.tap(find.text('Konfirmasi & Lanjut Bayar'));
    await tester.pumpAndSettle();

    // 12. pembayaran
    expect(find.text('Pembayaran'), findsOneWidget);
    await tester.tap(find.text('Transfer Virtual Account'));
    await tester.pumpAndSettle();
    expect(find.text('Bayar Sekarang (Rp180.000)'), findsOneWidget);
    await tester.tap(find.text('Bayar Sekarang (Rp180.000)'));
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();

    // 11. lacak — pesanan menunggu konfirmasi terapis
    expect(find.text('Menunggu Konfirmasi Terapis'), findsOneWidget);
    expect(find.text('4892'), findsOneWidget);
    await tester.tap(find.text('Beri Ulasan Terapis'));
    await tester.pumpAndSettle();

    // 13. ulasan
    expect(find.text('Bagaimana Pengalaman Anda?'), findsOneWidget);
    expect(find.text('Sangat Memuaskan & Profesional'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Bintang 4'));
    await tester.pumpAndSettle();
    expect(find.text('Memuaskan & Profesional'), findsOneWidget);

    await tester.ensureVisible(find.text('Kirim Ulasan & Selesai'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kirim Ulasan & Selesai'));
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();

    // Kembali ke Beranda + snackbar terima kasih.
    expect(find.text('Halo, Budi Santoso'), findsOneWidget);
    expect(
      find.text('Terima kasih! Ulasan Anda sudah terkirim.'),
      findsOneWidget,
    );
  });

  testWidgets('Beranda menampilkan tab Pesanan, Riwayat, Profil', (
    tester,
  ) async {
    await pumpApp(tester, signedIn: true);

    await tester.tap(find.bySemanticsLabel('Tab Pesanan'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Belum ada pesanan aktif'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Tab Riwayat'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Riwayat sesi pijat'), findsWidgets);

    await tester.tap(find.bySemanticsLabel('Tab Profil'));
    await tester.pumpAndSettle();
    expect(find.text('MASUK SEBAGAI PELANGGAN'), findsOneWidget);
    expect(find.text('Keluar'), findsOneWidget);
  });

  testWidgets('Keluar dari Profil menghapus sesi dan kembali ke Splash', (
    tester,
  ) async {
    final AuthStore auth = await pumpApp(tester, signedIn: true);

    await tester.tap(find.bySemanticsLabel('Tab Profil'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();

    expect(auth.isSignedIn, isFalse);
    expect(find.text('Mulai'), findsOneWidget);
  });

  testWidgets('Jadwal: panel tanggal/jam nonaktif saat "Sekarang" dipilih', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: JadwalScreen(draft: BookingDraft())),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Pilih “Jadwalkan Nanti” untuk menentukan tanggal & jam.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Jadwalkan Nanti'));
    await tester.pumpAndSettle();
    expect(
      find.text('Pilih “Jadwalkan Nanti” untuk menentukan tanggal & jam.'),
      findsNothing,
    );
  });

  testWidgets('Selesai ulasan pelanggan (lewati) kembali ke Beranda', (
    tester,
  ) async {
    await pumpApp(tester, signedIn: true);

    Navigator.of(tester.element(find.text('Halo, Budi Santoso'))).push(
      MaterialPageRoute<void>(
        builder: (_) => UlasanScreen(draft: BookingDraft()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Bagaimana Pengalaman Anda?'), findsOneWidget);

    await tester.tap(find.text('Lewati Ulasan'));
    await tester.pumpAndSettle();

    expect(find.text('Halo, Budi Santoso'), findsOneWidget);
  });

  // -------------------------------------------------------------------------
  // Peran Mitra / terapis (T02–T11)
  // -------------------------------------------------------------------------

  testWidgets('Beranda terapis: sakelar ketersediaan bisa dimatikan', (
    tester,
  ) async {
    await pumpApp(tester, signedIn: true, mitra: true);

    expect(find.text('Aktif'), findsOneWidget);
    expect(find.text('PENDAMPING SIAGA'), findsOneWidget);
    expect(find.text('Mas Hendra (~300m)'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Sakelar siap menerima pesanan'));
    await tester.pumpAndSettle();

    expect(find.text('Nonaktif'), findsOneWidget);
    expect(find.text('Aktif'), findsNothing);
  });

  testWidgets('Tab terapis: Jadwal, Saldo, Akun (pakai akun yang masuk)', (
    tester,
  ) async {
    await pumpApp(tester, signedIn: true, mitra: true);

    await tester.tap(find.bySemanticsLabel('Tab Jadwal'));
    await tester.pumpAndSettle();
    expect(find.text('Jadwal Terapis'), findsOneWidget);
    expect(find.text('Total 0 Sesi'), findsOneWidget);
    expect(find.text('Belum ada sesi hari ini'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Tab Saldo'));
    await tester.pumpAndSettle();
    expect(find.text('Dompet Pendapatan'), findsOneWidget);
    expect(find.text('Rp 0'), findsWidgets);

    await tester.tap(find.bySemanticsLabel('Tab Akun'));
    await tester.pumpAndSettle();
    expect(find.text('Slamet Riyadi'), findsOneWidget);
    expect(find.textContaining('0812-9876-5432'), findsOneWidget);
    expect(find.text('MASUK SEBAGAI MITRA'), findsOneWidget);
  });

  testWidgets('Pesanan pelanggan langsung masuk daftar panggilan terapis', (
    tester,
  ) async {
    await pumpApp(tester, signedIn: true, mitra: true);

    // Pelanggan memesan (store yang sama dipakai kedua peran).
    final CustomerOrder order = await CustomerStore.instance
        .createOrderFromDraft(BookingDraft());
    expect(order.status, OrderStatus.waitingTherapist);

    await tester.tap(find.bySemanticsLabel('Tab Pesanan'));
    await tester.pumpAndSettle();
    expect(find.text('Panggilan masuk (1)'), findsOneWidget);
    expect(find.textContaining('Pijat Relaksasi'), findsWidgets);

    await tester.tap(
      find.bySemanticsLabel('Pesanan masuk Pijat Relaksasi 90 menit'),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Pesanan Baru'), findsOneWidget);
    expect(find.text('Kode pesanan ${order.orderCode}'), findsOneWidget);
    expect(find.text('Pijat Relaksasi'), findsOneWidget);
    expect(find.text('90 Menit'), findsOneWidget);
  });

  testWidgets('Sakelar siap menerima tetap mati setelah refresh', (
    tester,
  ) async {
    await pumpApp(tester, signedIn: true, mitra: true);

    await tester.tap(find.bySemanticsLabel('Sakelar siap menerima pesanan'));
    await tester.pumpAndSettle();
    expect(find.text('Nonaktif'), findsOneWidget);

    // "Refresh": TherapistStore baru membaca state dari penyimpanan.
    final TherapistStore reloaded = TherapistStore.resetForTesting();
    await reloaded.ensureLoaded();
    expect(reloaded.available, isFalse);
  });

  testWidgets('Keluar dari tab Akun mitra menghapus sesi', (tester) async {
    final AuthStore auth = await pumpApp(tester, signedIn: true, mitra: true);

    await tester.tap(find.bySemanticsLabel('Tab Akun'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();

    expect(auth.isSignedIn, isFalse);
    expect(find.text('Mulai'), findsOneWidget);
  });

  testWidgets('Alur terapis lengkap: panggilan masuk → suara → diterima → '
      'panggil pendamping → tiba → layanan → selesai', (tester) async {
    await pumpApp(tester, signedIn: true, mitra: true);

    // Tab Pesanan → simulasi panggilan masuk.
    await tester.tap(find.bySemanticsLabel('Tab Pesanan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Uji Coba Panggilan Masuk'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // T03 — Pesanan Masuk.
    expect(find.text('Pesanan Baru'), findsOneWidget);
    expect(find.text('Sisa waktu: 30 detik'), findsOneWidget);

    // Terima butuh dua ketukan.
    await tester.tap(find.text('TERIMA (Ketuk 2x)'));
    await tester.pump();
    expect(find.text('KETUK LAGI UNTUK MENERIMA'), findsOneWidget);
    await tester.tap(find.text('KETUK LAGI UNTUK MENERIMA'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // T04 — Konfirmasi suara/getar.
    expect(find.text('Konfirmasi Pesanan'), findsOneWidget);
    expect(find.text('Mikrofon siap mendengarkan...'), findsOneWidget);
    await tester.tap(find.text('Nada Khusus'));
    await tester.pump();
    await tester.tap(
      find.bySemanticsLabel('Konfirmasi dengan suara, ucapkan Terima'),
    );
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 400));

    // T05 — Pesanan diterima (data pemesan dari database pelanggan).
    expect(find.text('Pesanan Diterima'), findsOneWidget);
    expect(find.text('Budi Santoso'), findsOneWidget);
    expect(find.text('Pukul 14:00 WIB'), findsOneWidget);
    await tester.tap(
      find.bySemanticsLabel('Panggil pendamping untuk dijemput ke lokasi'),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // T06 — Panggil pendamping (ketuk dua kali).
    expect(find.text('Panggil Pendamping'), findsWidgets);
    expect(find.text('3 Menit Tiba'), findsOneWidget);
    final Finder callButton = find.text('PANGGIL\nPENDAMPING');
    await tester.tap(callButton, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tap(callButton, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 400));

    // T07 — Status penjemputan.
    expect(find.text('Pendamping Menuju Anda'), findsOneWidget);
    expect(find.text('0812-9876-5432'), findsOneWidget);
    await tester.tap(find.text('Telepon Pendamping'));
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pump(const Duration(milliseconds: 400));

    // T08 — Tiba di lokasi.
    expect(find.text('Sudah Tiba di Lokasi'), findsOneWidget);
    expect(
      find.text('Rumah pagar putih sebelah warung Bu Ida'),
      findsOneWidget,
    );
    await tester.tap(find.text('Mulai Layanan'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // T09 — Layanan berlangsung (timer nyata, berjalan tiap detik).
    expect(find.textContaining('Pijat Relaksasi •'), findsOneWidget);
    expect(find.text('SESI AKTIF'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (Widget w) =>
            w is Text &&
            w.data != null &&
            RegExp(r'^\d{2}:\d{2}$').hasMatch(w.data!),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Selesaikan Layanan'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 400));

    // Kembali ke /mitra (bukan splash) + snackbar saldo 80% dari Rp140.000.
    expect(find.text('Dashboard Terapis'), findsOneWidget);
    expect(
      find.text('Layanan selesai. Saldo bertambah Rp112.000.'),
      findsOneWidget,
    );

    // Saldo & jadwal sekarang terisi dari sesi yang baru selesai.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Tab Saldo'));
    await tester.pumpAndSettle();
    expect(find.text('Rp 140.000'), findsOneWidget);
    expect(find.text('Rp 112.000'), findsOneWidget);
    expect(find.text('Rp 28.000'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Tab Jadwal'));
    await tester.pumpAndSettle();
    expect(find.text('Total 1 Sesi'), findsOneWidget);
    expect(find.text('Pijat Relaksasi 90 Mnt'), findsOneWidget);
    expect(find.text('Selesai'), findsOneWidget);
  });

  testWidgets('Pesanan masuk: tolak mengembalikan ke Beranda terapis', (
    tester,
  ) async {
    await pumpApp(tester, signedIn: true, mitra: true);

    await tester.tap(find.bySemanticsLabel('Tab Pesanan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Uji Coba Panggilan Masuk'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Pesanan Baru'), findsOneWidget);

    await tester.tap(find.text('TOLAK PESANAN'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Dashboard Terapis'), findsOneWidget);
    expect(
      find.text('Pesanan ditolak. Anda tetap siap menerima pesanan lain.'),
      findsOneWidget,
    );
  });

  testWidgets('Selesai layanan T09 kembali ke /mitra, bukan splash', (
    tester,
  ) async {
    await pumpApp(tester, signedIn: true, mitra: true);

    final CustomerOrder order = await TherapistStore.instance.createDemoOrder();
    await TherapistStore.instance.accept(order.id);
    await TherapistStore.instance.startService();

    Navigator.of(tester.element(find.text('Dashboard Terapis'))).push(
      MaterialPageRoute<void>(
        builder: (_) => LayananBerlangsungScreen(orderId: order.id),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('Pijat Relaksasi •'), findsOneWidget);

    await tester.tap(find.text('Selesaikan Layanan'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Dashboard Terapis'), findsOneWidget);
    expect(find.text('Mulai'), findsNothing);
  });
}
