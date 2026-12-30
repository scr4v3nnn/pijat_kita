import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/booking.dart';
import '../models/customer_models.dart';
import 'auth/auth_store.dart';
import 'customer_store.dart';

/// Satu baris pendapatan yang sudah masuk dompet terapis.
class TherapistEarning {
  const TherapistEarning({
    required this.orderId,
    required this.orderCode,
    required this.serviceName,
    required this.price,
    required this.therapistShare,
    required this.orgShare,
    required this.completedAt,
  });

  final String orderId;
  final String orderCode;
  final String serviceName;
  final int price;
  final int therapistShare;
  final int orgShare;
  final DateTime completedAt;

  Map<String, Object?> toMap() => <String, Object?>{
    'order_id': orderId,
    'order_code': orderCode,
    'service_name': serviceName,
    'price': price,
    'therapist_share': therapistShare,
    'org_share': orgShare,
    'completed_at': completedAt.toIso8601String(),
  };

  factory TherapistEarning.fromMap(Map<String, Object?> map) =>
      TherapistEarning(
        orderId: (map['order_id'] as String?) ?? '',
        orderCode: (map['order_code'] as String?) ?? '',
        serviceName: (map['service_name'] as String?) ?? '',
        price: (map['price'] as int?) ?? 0,
        therapistShare: (map['therapist_share'] as int?) ?? 0,
        orgShare: (map['org_share'] as int?) ?? 0,
        completedAt:
            DateTime.tryParse((map['completed_at'] as String?) ?? '') ??
            DateTime.now(),
      );
}

/// State terapis/mitra: ketersediaan, pesanan aktif, timer sesi, dan dompet.
///
/// Semua pesanan berasal dari [CustomerStore] (sumber data yang sama dengan
/// pelanggan), sedangkan status terapis (sakelar siap menerima, pesanan aktif,
/// waktu mulai sesi, dan riwayat pendapatan) disimpan di `shared_preferences`
/// sehingga tidak hilang saat aplikasi di-refresh.
class TherapistStore extends ChangeNotifier {
  TherapistStore({CustomerStore? orders, AuthStore? auth})
    : _orders = orders ?? CustomerStore.instance,
      _auth = auth ?? AuthStore.instance {
    _orders.addListener(_onOrdersChanged);
  }

  static const String _storageKey = 'pk_therapist_state';

  /// Porsi terapis dari nilai sesi (80% terapis, 20% operasional).
  static const int therapistPercent = 80;
  static const int orgPercent = 20;

  static TherapistStore _instance = TherapistStore();

  static TherapistStore get instance => _instance;

  @visibleForTesting
  static TherapistStore resetForTesting({
    CustomerStore? orders,
    AuthStore? auth,
  }) {
    _instance = TherapistStore(orders: orders, auth: auth);
    return _instance;
  }

  final CustomerStore _orders;
  final AuthStore _auth;

  bool _loaded = false;
  bool _available = true;
  String? _activeOrderId;
  DateTime? _sessionStartedAt;
  List<TherapistEarning> _earnings = <TherapistEarning>[];

  bool get isLoaded => _loaded;
  bool get available => _available;

  /// Pesanan pelanggan yang belum diambil terapis mana pun.
  List<CustomerOrder> get pendingOrders => _orders.orders
      .where((CustomerOrder o) => o.status == OrderStatus.waitingTherapist)
      .toList();

  /// Pesanan yang sedang ditangani terapis ini (belum selesai).
  CustomerOrder? get activeOrder {
    final CustomerOrder? order = _orders.findOrderById(_activeOrderId);
    if (order == null) return null;
    if (!order.status.isActive) return null;
    return order;
  }

  /// Waktu sesi dimulai (untuk timer T09), tersimpan lintas refresh.
  DateTime? get sessionStartedAt => _sessionStartedAt;

  List<TherapistEarning> get earnings =>
      List<TherapistEarning>.unmodifiable(_earnings);

  List<TherapistEarning> get todayEarnings => _earnings
      .where((TherapistEarning e) => _isSameDay(e.completedAt, DateTime.now()))
      .toList();

  int get todayGross => todayEarnings.fold<int>(
    0,
    (int sum, TherapistEarning e) => sum + e.price,
  );

  int get todayTherapistShare => todayEarnings.fold<int>(
    0,
    (int sum, TherapistEarning e) => sum + e.therapistShare,
  );

  int get todayOrgShare => todayEarnings.fold<int>(
    0,
    (int sum, TherapistEarning e) => sum + e.orgShare,
  );

  /// Pesanan yang sudah diterima (atau selesai) hari ini → daftar sesi T10.
  List<CustomerOrder> get todaySessions {
    final DateTime now = DateTime.now();
    final List<CustomerOrder> list =
        _orders.orders
            .where(
              (CustomerOrder o) =>
                  o.status != OrderStatus.waitingTherapist &&
                  o.status != OrderStatus.cancelled &&
                  (_isSameDay(o.createdAt, now) || o.scheduleDay == 'Hari Ini'),
            )
            .toList()
          ..sort(
            (CustomerOrder a, CustomerOrder b) =>
                a.createdAt.compareTo(b.createdAt),
          );
    return list;
  }

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Sisa waktu sesi untuk pesanan aktif (null bila sesi belum dimulai).
  Duration? remainingFor(CustomerOrder order) {
    final DateTime? started = _sessionStartedAt;
    if (started == null) return null;
    final Duration total = Duration(minutes: order.durationMinutes);
    final Duration elapsed = DateTime.now().difference(started);
    final Duration left = total - elapsed;
    return left.isNegative ? Duration.zero : left;
  }

  /// Muat state terapis dari penyimpanan lokal.
  Future<void> ensureLoaded() async {
    if (_loaded) return;
    await _orders.ensureLoaded();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_storageKey);
    if (raw != null && raw.trim().isNotEmpty) {
      try {
        final Map<String, Object?> map =
            jsonDecode(raw) as Map<String, Object?>;
        _available = (map['available'] as bool?) ?? true;
        _activeOrderId = map['active_order_id'] as String?;
        final String? started = map['session_started_at'] as String?;
        _sessionStartedAt = started == null ? null : DateTime.tryParse(started);
        final List<Object?> rows =
            (map['earnings'] as List<Object?>?) ?? <Object?>[];
        _earnings = rows
            .map(
              (Object? e) =>
                  TherapistEarning.fromMap(e! as Map<String, Object?>),
            )
            .toList();
      } catch (_) {
        // Data rusak → mulai dari keadaan awal.
      }
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(<String, Object?>{
        'available': _available,
        'active_order_id': _activeOrderId,
        'session_started_at': _sessionStartedAt?.toIso8601String(),
        'earnings': _earnings.map((TherapistEarning e) => e.toMap()).toList(),
      }),
    );
  }

  void _onOrdersChanged() {
    if (!_loaded) return;
    // Bila pesanan aktif dibatalkan pelanggan, lepaskan dari terapis.
    final CustomerOrder? order = _orders.findOrderById(_activeOrderId);
    if (order != null && order.status == OrderStatus.cancelled) {
      _activeOrderId = null;
      _sessionStartedAt = null;
      _persist();
    }
    notifyListeners();
  }

  /// Sakelar "Siap Menerima Pesanan" di beranda terapis.
  Future<void> setAvailable(bool value) async {
    await ensureLoaded();
    if (_available == value) return;
    _available = value;
    await _persist();
    notifyListeners();
  }

  /// Terapis menerima pesanan → status pesanan jadi "Dalam Perjalanan".
  Future<CustomerOrder?> accept(String orderId) async {
    await ensureLoaded();
    final CustomerOrder? order = _orders.findOrderById(orderId);
    if (order == null) return null;
    final String therapistName = _auth.user?.name ?? order.therapistName;
    await _orders.assignTherapist(orderId, therapistName);
    await _orders.updateOrderStatus(orderId, OrderStatus.onTheWay);
    _activeOrderId = orderId;
    _sessionStartedAt = null;
    await _persist();
    notifyListeners();
    return _orders.findOrderById(orderId);
  }

  /// Terapis menolak pesanan (pesanan tetap tersedia bagi terapis lain).
  Future<void> decline(String orderId) async {
    await ensureLoaded();
    notifyListeners();
  }

  /// Terapis tiba di lokasi (T08).
  Future<void> markArrived() async {
    await ensureLoaded();
    final String? id = _activeOrderId;
    if (id == null) return;
    await _orders.updateOrderStatus(id, OrderStatus.arrived);
    notifyListeners();
  }

  /// Sesi dimulai (T09) — timer berjalan dari waktu ini.
  Future<void> startService({DateTime? at}) async {
    await ensureLoaded();
    final String? id = _activeOrderId;
    if (id == null) return;
    _sessionStartedAt = at ?? DateTime.now();
    await _orders.updateOrderStatus(id, OrderStatus.inProgress);
    await _persist();
    notifyListeners();
  }

  /// Sesi selesai → pesanan berstatus selesai dan pendapatan masuk dompet.
  Future<TherapistEarning?> completeService() async {
    await ensureLoaded();
    final CustomerOrder? order = activeOrder;
    if (order == null) return null;
    final int share = (order.price * therapistPercent) ~/ 100;
    final TherapistEarning earning = TherapistEarning(
      orderId: order.id,
      orderCode: order.orderCode,
      serviceName: order.serviceName,
      price: order.price,
      therapistShare: share,
      orgShare: order.price - share,
      completedAt: DateTime.now(),
    );
    _earnings.add(earning);
    _activeOrderId = null;
    _sessionStartedAt = null;
    await _orders.updateOrderStatus(order.id, OrderStatus.completed);
    await _persist();
    notifyListeners();
    return earning;
  }

  /// Simulasi panggilan masuk: membuat pesanan pelanggan baru (menunggu
  /// terapis) sehingga layar T03 bisa didemokan tanpa perangkat kedua.
  Future<CustomerOrder> createDemoOrder() async {
    await ensureLoaded();
    return _orders.createOrderFromDraft(BookingDraft());
  }
}
