import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pijat_kita/data/customer_store.dart';
import 'package:pijat_kita/models/booking.dart';
import 'package:pijat_kita/models/customer_models.dart';
import 'package:pijat_kita/screens/customer/beranda_screen.dart';
import 'package:pijat_kita/screens/customer/pembayaran_screen.dart';
import 'package:pijat_kita/screens/customer/pilih_lokasi_screen.dart';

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

  setUp(() async {
    await CustomerStore.resetForTesting();
  });

  group('CustomerStore & Database CRUD', () {
    test(
      'seed awal memuat profil, 2 alamat, dan notifikasi sambutan',
      () async {
        final CustomerStore store = CustomerStore.instance;
        expect(store.isLoaded, isTrue);
        expect(store.account.name, 'Budi Santoso');
        expect(store.addresses.length, 2);
        expect(store.primaryAddress.label, 'Rumah Pribadi');
        expect(store.notifications.length, 1);
        expect(store.unreadNotificationCount, 1);
      },
    );

    test('CRUD alamat tersimpan dan perpindahan alamat utama', () async {
      final CustomerStore store = CustomerStore.instance;
      final SavedAddress added = await store.saveAddress(
        label: 'Apartemen Senayan',
        addressShort: 'Jl. Asia Afrika No. 8, Jakarta Pusat',
        addressFull: 'Apartemen Senayan Residence Tower B Lt. 12',
        note: 'Titip kartu akses di lobi',
        setAsPrimary: true,
      );

      expect(store.addresses.length, 3);
      expect(store.primaryAddress.id, added.id);

      final bool deleted = await store.deleteAddress(added.id);
      expect(deleted, isTrue);
      expect(store.addresses.length, 2);
      expect(store.primaryAddress.isPrimary, isTrue);
    });

    test(
      'buat pesanan → perbarui status → simpan ulasan → pindah ke riwayat',
      () async {
        final CustomerStore store = CustomerStore.instance;
        final BookingDraft draft =
            store.createDraftFromPreferences(
                service: mockServices[1], // Pijat Refleksi
                duration: mockDurations[2], // 120 Menit
                preference: mockTherapistPreferences[1], // Terapis Perempuan
              )
              ..paymentChannel = 'BCA'
              ..notes = 'Fokus telapak kaki';

        final CustomerOrder created = await store.createOrderFromDraft(draft);
        expect(store.activeOrders.length, 1);
        expect(store.historyOrders, isEmpty);
        expect(created.therapistName, 'Ibu Sari Dewi');
        expect(created.status, OrderStatus.waitingTherapist);

        await store.updateOrderStatus(created.id, OrderStatus.arrived);
        expect(store.findOrderById(created.id)?.status, OrderStatus.arrived);

        await store.submitReview(
          orderId: created.id,
          draft: draft,
          rating: 5,
          likedTags: const <String>['Ramah & Sopan', 'Tepat Waktu'],
          comment: 'Sangat nyaman dan profesional',
        );

        expect(store.activeOrders, isEmpty);
        expect(store.historyOrders.length, 1);
        final CustomerOrder completed = store.historyOrders.first;
        expect(completed.status, OrderStatus.completed);
        expect(completed.review?.rating, 5);
        expect(completed.review?.comment, 'Sangat nyaman dan profesional');
      },
    );

    test('update profil dan preferensi aksesibilitas tersimpan', () async {
      final CustomerStore store = CustomerStore.instance;
      await store.updateAccount(
        name: 'Rizky Pratama',
        phone: '813-9988-7766',
        email: 'rizky@pijatkita.id',
      );
      await store.updateSettings(
        store.settings.copyWith(
          voiceNarration: true,
          defaultPaymentId: 'va',
          highContrastMap: true,
        ),
      );

      expect(store.account.name, 'Rizky Pratama');
      expect(store.settings.voiceNarration, isTrue);
      expect(store.settings.defaultPaymentId, 'va');
      expect(store.settings.highContrastMap, isTrue);
    });
  });

  group('Alur UI Pelanggan Tersinkron Database', () {
    Future<void> setPhoneViewport(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    testWidgets('Pembayaran menyimpan pesanan aktif ke tab Pesanan & Beranda', (
      tester,
    ) async {
      await setPhoneViewport(tester);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (BuildContext context) => const BerandaScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Buat pesanan langsung lewat PembayaranScreen untuk uji persistensi.
      final BookingDraft draft = CustomerStore.instance
          .createDraftFromPreferences();
      Navigator.of(tester.element(find.byType(BerandaScreen))).push(
        MaterialPageRoute<void>(builder: (_) => PembayaranScreen(draft: draft)),
      );
      await tester.pumpAndSettle();

      // Pilih channel GoPay lalu bayar.
      expect(find.text('GoPay'), findsOneWidget);
      await tester.tap(find.text('OVO'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bayar Sekarang (Rp140.000)'));
      await tester.pump(const Duration(milliseconds: 900));
      await tester.pumpAndSettle();

      // LacakScreen tampil dengan pesanan live (menunggu terapis).
      expect(find.text('Menunggu Konfirmasi Terapis'), findsOneWidget);

      // Simulasi terapis menerima pesanan (di aplikasi: dari akun mitra).
      await CustomerStore.instance.updateOrderStatus(
        CustomerStore.instance.activeOrders.first.id,
        OrderStatus.onTheWay,
      );
      await tester.pumpAndSettle();
      expect(find.text('Terapis Dalam Perjalanan'), findsOneWidget);
      expect(find.text('Tandai Sudah Tiba'), findsOneWidget);

      // Simulasi status maju ke Tiba di Lokasi.
      await tester.tap(find.text('Tandai Sudah Tiba'));
      await tester.pumpAndSettle();
      expect(find.text('Terapis Tiba di Lokasi'), findsOneWidget);

      // Kembali ke Beranda: banner pesanan aktif muncul.
      Navigator.of(tester.element(find.text('Lacak Pesanan'))).pop();
      await tester.pumpAndSettle();
      expect(find.textContaining('PESANAN AKTIF'), findsOneWidget);

      // Buka tab Pesanan: kartu pesanan aktif tampil dan bisa dibatalkan.
      await tester.tap(find.bySemanticsLabel('Tab Pesanan'));
      await tester.pumpAndSettle();
      expect(find.text('1 AKTIF'), findsOneWidget);
      expect(find.text('Batalkan Pesanan'), findsOneWidget);

      await tester.tap(find.text('Batalkan Pesanan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ya, Batalkan'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Belum ada pesanan aktif'), findsOneWidget);

      // Pesanan yang dibatalkan pindah ke tab Riwayat.
      await tester.tap(find.bySemanticsLabel('Tab Riwayat'));
      await tester.pumpAndSettle();
      expect(find.text('DIBATALKAN'), findsOneWidget);
      expect(find.text('Pesan Lagi'), findsOneWidget);
    });

    testWidgets('PilihLokasiScreen: ubah alamat memilih Kantor SCBD', (
      tester,
    ) async {
      await setPhoneViewport(tester);
      final BookingDraft draft = CustomerStore.instance
          .createDraftFromPreferences();
      await tester.pumpWidget(
        MaterialApp(home: PilihLokasiScreen(draft: draft)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Rumah Pribadi'), findsOneWidget);
      await tester.tap(find.text('Ubah'));
      await tester.pumpAndSettle();

      expect(find.text('Pilih Alamat Layanan'), findsOneWidget);
      await tester.tap(find.text('Kantor SCBD'));
      await tester.pumpAndSettle();

      expect(draft.addressLabel, 'Kantor SCBD');
      expect(find.text('Kantor SCBD'), findsOneWidget);
    });

    testWidgets('Tab Profil menampilkan alamat tersimpan & pengaturan', (
      tester,
    ) async {
      await setPhoneViewport(tester);
      await tester.pumpWidget(const MaterialApp(home: BerandaScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Tab Profil'));
      await tester.pumpAndSettle();

      expect(find.text('ALAMAT TERSIMPAN'), findsOneWidget);
      expect(find.text('Kantor SCBD'), findsOneWidget);
      expect(find.text('METODE PEMBAYARAN FAVORIT'), findsOneWidget);
      expect(find.text('AKSESIBILITAS & NOTIFIKASI'), findsOneWidget);
    });
  });
}
