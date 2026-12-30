import '../models/customer_models.dart';
import 'customer_database_web.dart'
    if (dart.library.io) 'customer_database_io.dart'
    as platform;

/// Kontrak penyimpanan data lokal untuk modul Pelanggan PijatKita.
///
/// Pada Android/iOS memakai SQLite (`sqflite`) secara native; pada Desktop
/// memakai penyimpanan berkas JSON lokal; pada Web & environment pengujian
/// memakai implementasi memori agar tetap cepat dan deterministik.
abstract class CustomerDatabaseBackend {
  Future<void> init();

  Future<CustomerAccount?> getAccount();
  Future<void> saveAccount(CustomerAccount account);

  Future<List<SavedAddress>> getAddresses();
  Future<void> upsertAddress(SavedAddress address);
  Future<void> deleteAddress(String id);
  Future<void> setPrimaryAddress(String id);

  Future<List<CustomerOrder>> getOrders();
  Future<void> upsertOrder(CustomerOrder order);
  Future<void> updateOrderStatus(String orderId, OrderStatus status);

  Future<List<OrderReview>> getReviews();
  Future<void> saveReview(OrderReview review);

  Future<List<CustomerNotification>> getNotifications();
  Future<void> insertNotification(CustomerNotification notification);
  Future<void> markNotificationRead(String id);
  Future<void> markAllNotificationsRead();

  Future<CustomerSettings> getSettings();
  Future<void> saveSettings(CustomerSettings settings);

  Future<void> clearAll();
}

/// Membuat backend database terbaik sesuai platform yang sedang berjalan.
CustomerDatabaseBackend createPlatformCustomerDatabase() =>
    platform.createCustomerDatabaseBackend();

/// Implementasi database dalam memori (dipakai di Web & unit/widget test).
class MemoryCustomerDatabase implements CustomerDatabaseBackend {
  CustomerAccount? _account;
  final List<SavedAddress> _addresses = <SavedAddress>[];
  final List<CustomerOrder> _orders = <CustomerOrder>[];
  final List<OrderReview> _reviews = <OrderReview>[];
  final List<CustomerNotification> _notifications = <CustomerNotification>[];
  CustomerSettings _settings = const CustomerSettings();

  @override
  Future<void> init() async {}

  @override
  Future<CustomerAccount?> getAccount() async => _account;

  @override
  Future<void> saveAccount(CustomerAccount account) async {
    _account = account;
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
  }

  @override
  Future<void> deleteAddress(String id) async {
    _addresses.removeWhere((SavedAddress a) => a.id == id);
    if (_addresses.isNotEmpty &&
        !_addresses.any((SavedAddress a) => a.isPrimary)) {
      _addresses[0] = _addresses[0].copyWith(isPrimary: true);
    }
  }

  @override
  Future<void> setPrimaryAddress(String id) async {
    for (int i = 0; i < _addresses.length; i++) {
      _addresses[i] = _addresses[i].copyWith(isPrimary: _addresses[i].id == id);
    }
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
  }

  @override
  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    final int idx = _orders.indexWhere((CustomerOrder o) => o.id == orderId);
    if (idx >= 0) {
      _orders[idx] = _orders[idx].copyWith(
        status: status,
        updatedAt: DateTime.now(),
      );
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
  }

  @override
  Future<void> markNotificationRead(String id) async {
    final int idx = _notifications.indexWhere(
      (CustomerNotification n) => n.id == id,
    );
    if (idx >= 0) {
      _notifications[idx] = _notifications[idx].copyWith(isRead: true);
    }
  }

  @override
  Future<void> markAllNotificationsRead() async {
    for (int i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
  }

  @override
  Future<CustomerSettings> getSettings() async => _settings;

  @override
  Future<void> saveSettings(CustomerSettings settings) async {
    _settings = settings;
  }

  @override
  Future<void> clearAll() async {
    _account = null;
    _addresses.clear();
    _orders.clear();
    _reviews.clear();
    _notifications.clear();
    _settings = const CustomerSettings();
  }
}
