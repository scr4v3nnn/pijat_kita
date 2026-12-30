import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/customer_models.dart';
import 'customer_database.dart';

/// Penyimpanan lokal modul pelanggan di atas `shared_preferences`.
///
/// Dipakai di Flutter Web (localStorage) supaya profil, alamat, pesanan,
/// riwayat, ulasan, dan notifikasi tetap ada setelah halaman di-refresh.
class PrefsCustomerDatabase implements CustomerDatabaseBackend {
  static const String _kAccount = 'pk_cust_account';
  static const String _kAddresses = 'pk_cust_addresses';
  static const String _kOrders = 'pk_cust_orders';
  static const String _kReviews = 'pk_cust_reviews';
  static const String _kNotifications = 'pk_cust_notifications';
  static const String _kSettings = 'pk_cust_settings';

  SharedPreferences? _prefs;
  CustomerAccount? _account;
  List<SavedAddress> _addresses = <SavedAddress>[];
  List<CustomerOrder> _orders = <CustomerOrder>[];
  List<OrderReview> _reviews = <OrderReview>[];
  List<CustomerNotification> _notifications = <CustomerNotification>[];
  CustomerSettings _settings = const CustomerSettings();

  Future<SharedPreferences> _p() async =>
      _prefs ??= await SharedPreferences.getInstance();

  List<Map<String, Object?>> _decodeList(String? raw) {
    if (raw == null || raw.trim().isEmpty) return <Map<String, Object?>>[];
    try {
      final List<Object?> decoded = jsonDecode(raw) as List<Object?>;
      return decoded.cast<Map<String, Object?>>();
    } catch (_) {
      return <Map<String, Object?>>[];
    }
  }

  @override
  Future<void> init() async {
    final SharedPreferences prefs = await _p();

    final String? accountRaw = prefs.getString(_kAccount);
    if (accountRaw != null && accountRaw.isNotEmpty) {
      try {
        _account = CustomerAccount.fromMap(
          jsonDecode(accountRaw) as Map<String, Object?>,
        );
      } catch (_) {
        _account = null;
      }
    }
    _addresses = _decodeList(prefs.getString(_kAddresses))
        .map(SavedAddress.fromMap)
        .toList();
    _orders = _decodeList(prefs.getString(_kOrders))
        .map((Map<String, Object?> m) => CustomerOrder.fromMap(m))
        .toList();
    _reviews = _decodeList(prefs.getString(_kReviews))
        .map(OrderReview.fromMap)
        .toList();
    _notifications = _decodeList(prefs.getString(_kNotifications))
        .map(CustomerNotification.fromMap)
        .toList();

    final String? settingsRaw = prefs.getString(_kSettings);
    if (settingsRaw != null && settingsRaw.isNotEmpty) {
      try {
        final Map<String, Object?> map =
            jsonDecode(settingsRaw) as Map<String, Object?>;
        _settings = CustomerSettings.fromKeyValues(
          map.map((String k, Object? v) => MapEntry<String, String>(k, '$v')),
        );
      } catch (_) {
        _settings = const CustomerSettings();
      }
    }
  }

  Future<void> _saveAccount() async {
    final SharedPreferences prefs = await _p();
    if (_account == null) {
      await prefs.remove(_kAccount);
    } else {
      await prefs.setString(_kAccount, jsonEncode(_account!.toMap()));
    }
  }

  Future<void> _saveAddresses() async {
    final SharedPreferences prefs = await _p();
    await prefs.setString(
      _kAddresses,
      jsonEncode(_addresses.map((SavedAddress a) => a.toMap()).toList()),
    );
  }

  Future<void> _saveOrders() async {
    final SharedPreferences prefs = await _p();
    await prefs.setString(
      _kOrders,
      jsonEncode(_orders.map((CustomerOrder o) => o.toMap()).toList()),
    );
  }

  Future<void> _saveReviews() async {
    final SharedPreferences prefs = await _p();
    await prefs.setString(
      _kReviews,
      jsonEncode(_reviews.map((OrderReview r) => r.toMap()).toList()),
    );
  }

  Future<void> _saveNotifications() async {
    final SharedPreferences prefs = await _p();
    await prefs.setString(
      _kNotifications,
      jsonEncode(
        _notifications.map((CustomerNotification n) => n.toMap()).toList(),
      ),
    );
  }

  Future<void> _saveSettings() async {
    final SharedPreferences prefs = await _p();
    await prefs.setString(_kSettings, jsonEncode(_settings.toKeyValues()));
  }

  @override
  Future<CustomerAccount?> getAccount() async => _account;

  @override
  Future<void> saveAccount(CustomerAccount account) async {
    _account = account;
    await _saveAccount();
  }

  @override
  Future<List<SavedAddress>> getAddresses() async =>
      List<SavedAddress>.unmodifiable(_addresses);

  @override
  Future<void> upsertAddress(SavedAddress address) async {
    if (address.isPrimary) {
      for (int i = 0; i < _addresses.length; i++) {
        _addresses[i] = _addresses[i].copyWith(isPrimary: false);
      }
    }
    final int idx = _addresses.indexWhere(
      (SavedAddress a) => a.id == address.id,
    );
    if (idx >= 0) {
      _addresses[idx] = address;
    } else {
      _addresses.add(address);
    }
    await _saveAddresses();
  }

  @override
  Future<void> deleteAddress(String id) async {
    _addresses.removeWhere((SavedAddress a) => a.id == id);
    if (_addresses.isNotEmpty &&
        !_addresses.any((SavedAddress a) => a.isPrimary)) {
      _addresses[0] = _addresses[0].copyWith(isPrimary: true);
    }
    await _saveAddresses();
  }

  @override
  Future<void> setPrimaryAddress(String id) async {
    for (int i = 0; i < _addresses.length; i++) {
      _addresses[i] = _addresses[i].copyWith(isPrimary: _addresses[i].id == id);
    }
    await _saveAddresses();
  }

  @override
  Future<List<CustomerOrder>> getOrders() async {
    final Map<String, OrderReview> reviewByOrder = <String, OrderReview>{
      for (final OrderReview r in _reviews) r.orderId: r,
    };
    final List<CustomerOrder> sorted =
        _orders
            .map((CustomerOrder o) => o.copyWith(review: reviewByOrder[o.id]))
            .toList()
          ..sort(
            (CustomerOrder a, CustomerOrder b) =>
                b.createdAt.compareTo(a.createdAt),
          );
    return sorted;
  }

  @override
  Future<void> upsertOrder(CustomerOrder order) async {
    final int idx = _orders.indexWhere((CustomerOrder o) => o.id == order.id);
    if (idx >= 0) {
      _orders[idx] = order;
    } else {
      _orders.add(order);
    }
    await _saveOrders();
  }

  @override
  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    final int idx = _orders.indexWhere((CustomerOrder o) => o.id == orderId);
    if (idx >= 0) {
      _orders[idx] = _orders[idx].copyWith(
        status: status,
        updatedAt: DateTime.now(),
      );
      await _saveOrders();
    }
  }

  @override
  Future<List<OrderReview>> getReviews() async =>
      List<OrderReview>.unmodifiable(_reviews);

  @override
  Future<void> saveReview(OrderReview review) async {
    final int idx = _reviews.indexWhere(
      (OrderReview r) => r.orderId == review.orderId,
    );
    if (idx >= 0) {
      _reviews[idx] = review;
    } else {
      _reviews.add(review);
    }
    await _saveReviews();
  }

  @override
  Future<List<CustomerNotification>> getNotifications() async {
    final List<CustomerNotification> sorted =
        List<CustomerNotification>.from(_notifications)..sort(
          (CustomerNotification a, CustomerNotification b) =>
              b.createdAt.compareTo(a.createdAt),
        );
    return sorted;
  }

  @override
  Future<void> insertNotification(CustomerNotification notification) async {
    _notifications.add(notification);
    await _saveNotifications();
  }

  @override
  Future<void> markNotificationRead(String id) async {
    final int idx = _notifications.indexWhere(
      (CustomerNotification n) => n.id == id,
    );
    if (idx >= 0) {
      _notifications[idx] = _notifications[idx].copyWith(isRead: true);
      await _saveNotifications();
    }
  }

  @override
  Future<void> markAllNotificationsRead() async {
    for (int i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    await _saveNotifications();
  }

  @override
  Future<CustomerSettings> getSettings() async => _settings;

  @override
  Future<void> saveSettings(CustomerSettings settings) async {
    _settings = settings;
    await _saveSettings();
  }

  @override
  Future<void> clearAll() async {
    _account = null;
    _addresses = <SavedAddress>[];
    _orders = <CustomerOrder>[];
    _reviews = <OrderReview>[];
    _notifications = <CustomerNotification>[];
    _settings = const CustomerSettings();
    final SharedPreferences prefs = await _p();
    await prefs.remove(_kAccount);
    await prefs.remove(_kAddresses);
    await prefs.remove(_kOrders);
    await prefs.remove(_kReviews);
    await prefs.remove(_kNotifications);
    await prefs.remove(_kSettings);
  }
}
