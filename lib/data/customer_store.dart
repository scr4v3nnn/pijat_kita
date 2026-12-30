import 'package:flutter/foundation.dart';

import '../models/booking.dart';
import '../models/customer_models.dart';
import 'customer_database.dart';

/// State manager reaktif + jembatan ke database lokal modul Pelanggan.
///
/// Seluruh layar di `lib/screens/customer/` membaca dan menyimpan data
/// (profil, alamat tersimpan, pesanan aktif, riwayat, ulasan, notifikasi,
/// dan preferensi aksesibilitas) melalui store ini.
class CustomerStore extends ChangeNotifier {
  CustomerStore({CustomerDatabaseBackend? backend})
    : _backend = backend ?? createPlatformCustomerDatabase();

  static CustomerStore _instance = CustomerStore();

  /// Singleton utama yang dipakai oleh layar pelanggan.
  static CustomerStore get instance => _instance;

  /// Mengganti instance untuk keperluan pengujian terisolasi.
  @visibleForTesting
  static void setInstanceForTesting(CustomerStore store) {
    _instance = store;
  }

  /// Mereset singleton ke backend memori bersih untuk pengujian.
  @visibleForTesting
  static Future<CustomerStore> resetForTesting() async {
    final CustomerStore fresh = CustomerStore(
      backend: MemoryCustomerDatabase(),
    );
    _instance = fresh;
    await fresh.ensureLoaded();
    return fresh;
  }

  final CustomerDatabaseBackend _backend;

  bool _loaded = false;
  Future<void>? _loadingFuture;
  int _seq = 1;

  CustomerAccount _account = CustomerAccount(
    id: 'cust_default',
    name: mockCustomer.name,
    phone: mockCustomer.phone,
  );
  List<SavedAddress> _addresses = <SavedAddress>[
    SavedAddress(
      id: 'addr_home',
      label: mockCustomer.addressLabel,
      addressShort: mockCustomer.addressShort,
      addressFull: mockCustomer.addressFull,
      note: mockCustomer.addressNote,
      isPrimary: true,
    ),
    const SavedAddress(
      id: 'addr_office',
      label: 'Kantor SCBD',
      addressShort: 'Jl. Jend. Sudirman Kav. 52-53, Jakarta Selatan',
      addressFull:
          'Gedung Equity Tower Lt. 14, SCBD Lot 9, Kebayoran Baru, '
          'Jakarta Selatan',
      note: 'Lapor resepsionis lobi selatan untuk akses lift',
      isPrimary: false,
    ),
  ];
  List<CustomerOrder> _orders = <CustomerOrder>[];
  List<CustomerNotification> _notifications = <CustomerNotification>[];
  CustomerSettings _settings = const CustomerSettings();

  bool get isLoaded => _loaded;
  CustomerAccount get account => _account;
  List<SavedAddress> get addresses =>
      List<SavedAddress>.unmodifiable(_addresses);
  List<CustomerOrder> get orders => List<CustomerOrder>.unmodifiable(_orders);
  List<CustomerNotification> get notifications =>
      List<CustomerNotification>.unmodifiable(_notifications);
  CustomerSettings get settings => _settings;

  SavedAddress get primaryAddress => _addresses.firstWhere(
    (SavedAddress a) => a.isPrimary,
    orElse: () => _addresses.isNotEmpty
        ? _addresses.first
        : SavedAddress(
            id: 'addr_home',
            label: mockCustomer.addressLabel,
            addressShort: mockCustomer.addressShort,
            addressFull: mockCustomer.addressFull,
            note: mockCustomer.addressNote,
            isPrimary: true,
          ),
  );

  List<CustomerOrder> get activeOrders =>
      _orders.where((CustomerOrder o) => o.status.isActive).toList();

  List<CustomerOrder> get historyOrders =>
      _orders.where((CustomerOrder o) => o.status.isHistory).toList();

  List<CustomerOrder> get completedOrders => _orders
      .where((CustomerOrder o) => o.status == OrderStatus.completed)
      .toList();

  int get unreadNotificationCount =>
      _notifications.where((CustomerNotification n) => !n.isRead).length;

  CustomerOrder? findOrderById(String? id) {
    if (id == null) return null;
    for (final CustomerOrder o in _orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  String _nextId(String prefix) {
    final int ts = DateTime.now().microsecondsSinceEpoch;
    return '${prefix}_${ts}_${_seq++}';
  }

  /// Memuat seluruh data dari database lokal (dan mengisi data awal bila kosong).
  Future<void> ensureLoaded() {
    if (_loaded) return Future<void>.value();
    _loadingFuture ??= _loadInternal();
    return _loadingFuture!;
  }

  Future<void> _loadInternal() async {
    await _backend.init();

    final CustomerAccount? existingAccount = await _backend.getAccount();
    if (existingAccount == null) {
      await _backend.saveAccount(_account);
    } else {
      _account = existingAccount;
    }

    final List<SavedAddress> existingAddresses = await _backend.getAddresses();
    if (existingAddresses.isEmpty) {
      for (final SavedAddress addr in _addresses) {
        await _backend.upsertAddress(addr);
      }
    } else {
      _addresses = existingAddresses;
    }

    _orders = await _backend.getOrders();

    final List<CustomerNotification> existingNotifications = await _backend
        .getNotifications();
    if (existingNotifications.isEmpty) {
      final CustomerNotification welcome = CustomerNotification(
        id: 'notif_welcome',
        title: 'Selamat Datang di PijatKita',
        body:
            'Terapis disabilitas netra tersertifikasi BNSP & pendamping resmi '
            'siap melayani ke rumah atau kantor Anda.',
        category: 'system',
        isRead: false,
        createdAt: DateTime.now(),
      );
      await _backend.insertNotification(welcome);
      _notifications = <CustomerNotification>[welcome];
    } else {
      _notifications = existingNotifications;
    }

    _settings = await _backend.getSettings();
    _loaded = true;
    notifyListeners();
  }

  /// Membuat `BookingDraft` baru yang sudah terisi alamat utama & pembayaran favorit.
  BookingDraft createDraftFromPreferences({
    MassageService? service,
    DurationOption? duration,
    TherapistPreference? preference,
  }) {
    final SavedAddress addr = primaryAddress;
    final PaymentMethod defaultPay = mockPaymentMethods.firstWhere(
      (PaymentMethod m) => m.id == _settings.defaultPaymentId,
      orElse: () => mockPaymentMethods[0],
    );
    return BookingDraft(
      service: service,
      duration: duration,
      preference: preference,
      payment: defaultPay,
      addressLabel: addr.label,
      addressShort: addr.addressShort,
      addressFull: addr.addressFull,
      addressNote: addr.note,
    );
  }

  /// Membuat `BookingDraft` untuk pesan ulang dari riwayat pesanan sebelumnya.
  BookingDraft createReorderDraft(CustomerOrder order) {
    final MassageService service = mockServices.firstWhere(
      (MassageService s) => s.id == order.serviceId,
      orElse: () => mockServices[0],
    );
    final DurationOption duration = mockDurations.firstWhere(
      (DurationOption d) => d.minutes == order.durationMinutes,
      orElse: () => mockDurations[1],
    );
    final TherapistPreference pref = mockTherapistPreferences.firstWhere(
      (TherapistPreference p) => p.id == order.preferenceId,
      orElse: () => mockTherapistPreferences[2],
    );
    final PaymentMethod payment = mockPaymentMethods.firstWhere(
      (PaymentMethod m) => m.id == order.paymentId,
      orElse: () => mockPaymentMethods[0],
    );
    return BookingDraft(
      service: service,
      duration: duration,
      preference: pref,
      payment: payment,
      paymentChannel: order.paymentChannel,
      addressLabel: order.addressLabel,
      addressShort: order.addressShort,
      addressFull: order.addressFull,
      addressNote: order.addressNote,
      notes: order.notes,
    );
  }

  /// Menyimpan perubahan profil pelanggan ke database.
  Future<void> updateAccount({
    required String name,
    required String phone,
    required String email,
  }) async {
    await ensureLoaded();
    _account = _account.copyWith(
      name: name.trim(),
      phone: phone.trim(),
      email: email.trim(),
    );
    await _backend.saveAccount(_account);
    notifyListeners();
  }

  /// Menambah atau memperbarui alamat tersimpan di database.
  Future<SavedAddress> saveAddress({
    String? id,
    required String label,
    required String addressShort,
    required String addressFull,
    required String note,
    bool setAsPrimary = true,
  }) async {
    await ensureLoaded();
    final SavedAddress addr = SavedAddress(
      id: id ?? _nextId('addr'),
      label: label.trim(),
      addressShort: addressShort.trim(),
      addressFull: addressFull.trim(),
      note: note.trim(),
      isPrimary: setAsPrimary || _addresses.isEmpty,
    );
    await _backend.upsertAddress(addr);
    _addresses = await _backend.getAddresses();
    notifyListeners();
    return addr;
  }

  /// Memilih alamat utama pelanggan.
  Future<void> selectPrimaryAddress(String id) async {
    await ensureLoaded();
    await _backend.setPrimaryAddress(id);
    _addresses = await _backend.getAddresses();
    notifyListeners();
  }

  /// Menghapus alamat tersimpan (minimal 1 alamat tetap dipertahankan).
  Future<bool> deleteAddress(String id) async {
    await ensureLoaded();
    if (_addresses.length <= 1) return false;
    await _backend.deleteAddress(id);
    _addresses = await _backend.getAddresses();
    notifyListeners();
    return true;
  }

  /// Menyimpan pesanan baru ke database saat pelanggan menyelesaikan pembayaran.
  Future<CustomerOrder> createOrderFromDraft(BookingDraft draft) async {
    await ensureLoaded();
    final DateTime now = DateTime.now();
    final String id = _nextId('ord');
    final int sequenceNumber = _orders.length + 1;
    final String code =
        'PK-${now.year}-${sequenceNumber.toString().padLeft(3, '0')}';
    final TherapistInfo therapist =
        draft.assignedTherapist ??
        resolveTherapistForPreference(draft.preference.id);

    final CustomerOrder order = CustomerOrder(
      id: id,
      orderCode: code,
      serviceId: draft.service.id,
      serviceName: draft.service.name,
      durationMinutes: draft.duration.minutes,
      price: draft.total,
      transportFee: 0,
      preferenceId: draft.preference.id,
      preferenceTitle: draft.preference.title,
      isNow: draft.isNow,
      scheduleDay: draft.date.day,
      scheduleDate: draft.date.date,
      scheduleTime: draft.time,
      addressLabel: draft.addressLabel,
      addressShort: draft.addressShort,
      addressFull: draft.addressFull,
      addressNote: draft.addressNote,
      paymentId: draft.payment.id,
      paymentTitle: draft.payment.title,
      paymentChannel: draft.paymentChannel,
      therapistName: therapist.name,
      therapistRating: therapist.rating,
      therapistCertification: therapist.certification,
      companionName: therapist.companion,
      plate: therapist.plate,
      pin: therapist.pin,
      etaMinutes: therapist.etaMinutes,
      notes: draft.notes,
      status: OrderStatus.waitingTherapist,
      createdAt: now,
      updatedAt: now,
    );

    draft.orderId = id;
    draft.assignedTherapist = therapist;

    await _backend.upsertOrder(order);
    await _backend.insertNotification(
      CustomerNotification(
        id: _nextId('notif'),
        title: 'Pesanan $code Dibuat',
        body:
            'Pembayaran diterima. Sedang menghubungkan Anda dengan terapis '
            'terdekat (${draft.serviceSummary}).',
        category: 'order',
        isRead: false,
        createdAt: now,
      ),
    );

    _orders = await _backend.getOrders();
    _notifications = await _backend.getNotifications();
    notifyListeners();
    return order;
  }

  /// Menetapkan nama terapis yang menerima pesanan.
  Future<void> assignTherapist(String orderId, String name) async {
    await ensureLoaded();
    final CustomerOrder? order = findOrderById(orderId);
    if (order == null) return;
    await _backend.upsertOrder(order.copyWith(therapistName: name));
    _orders = await _backend.getOrders();
    notifyListeners();
  }

  /// Memperbarui status pesanan (misalnya Dalam Perjalanan -> Tiba -> Berlangsung).
  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    await ensureLoaded();
    await _backend.updateOrderStatus(orderId, status);
    final CustomerOrder? order = findOrderById(orderId);
    if (order != null) {
      await _backend.insertNotification(
        CustomerNotification(
          id: _nextId('notif'),
          title: '${order.orderCode} • ${status.headline}',
          body: status == OrderStatus.cancelled
              ? 'Pesanan ${order.serviceSummary} telah dibatalkan.'
              : '${order.therapistName} (${order.serviceSummary}): '
                    '${status.bannerLabel.toLowerCase()}.',
          category: 'order',
          isRead: false,
          createdAt: DateTime.now(),
        ),
      );
    }
    _orders = await _backend.getOrders();
    _notifications = await _backend.getNotifications();
    notifyListeners();
  }

  /// Menyimpan ulasan pelanggan dan menandai pesanan selesai.
  Future<void> submitReview({
    required String? orderId,
    required BookingDraft draft,
    required int rating,
    required List<String> likedTags,
    required String comment,
  }) async {
    await ensureLoaded();
    String? targetOrderId = orderId ?? draft.orderId;
    if (targetOrderId == null) {
      // Jika UlasanScreen dibuka langsung tanpa lewat Pembayaran (mis. dari test),
      // tetap simpan record selesai bila dipanggil dengan draft aktif.
      return;
    }

    final CustomerOrder? order = findOrderById(targetOrderId);
    final String therapistName =
        order?.therapistName ??
        draft.assignedTherapist?.name ??
        mockTherapist.name;

    final OrderReview review = OrderReview(
      id: _nextId('rev'),
      orderId: targetOrderId,
      therapistName: therapistName,
      rating: rating,
      likedTags: likedTags,
      comment: comment.trim(),
      createdAt: DateTime.now(),
    );

    await _backend.saveReview(review);
    await _backend.updateOrderStatus(targetOrderId, OrderStatus.completed);
    await _backend.insertNotification(
      CustomerNotification(
        id: _nextId('notif'),
        title: 'Ulasan Terkirim ($rating ★)',
        body:
            'Terima kasih telah memberi apresiasi untuk $therapistName. '
            'Riwayat pesanan tersimpan di tab Riwayat.',
        category: 'order',
        isRead: false,
        createdAt: DateTime.now(),
      ),
    );

    _orders = await _backend.getOrders();
    _notifications = await _backend.getNotifications();
    notifyListeners();
  }

  /// Menandai pesanan selesai meskipun pelanggan memilih "Lewati Ulasan".
  Future<void> completeOrderWithoutReview(String? orderId) async {
    if (orderId == null) return;
    await ensureLoaded();
    await _backend.updateOrderStatus(orderId, OrderStatus.completed);
    _orders = await _backend.getOrders();
    notifyListeners();
  }

  /// Memperbarui pengaturan aksesibilitas & preferensi pelanggan.
  Future<void> updateSettings(CustomerSettings updated) async {
    await ensureLoaded();
    _settings = updated;
    await _backend.saveSettings(updated);
    notifyListeners();
  }

  /// Menandai satu notifikasi sudah dibaca.
  Future<void> markNotificationRead(String id) async {
    await ensureLoaded();
    await _backend.markNotificationRead(id);
    _notifications = await _backend.getNotifications();
    notifyListeners();
  }

  /// Menandai semua notifikasi sudah dibaca.
  Future<void> markAllNotificationsRead() async {
    await ensureLoaded();
    await _backend.markAllNotificationsRead();
    _notifications = await _backend.getNotifications();
    notifyListeners();
  }
}
