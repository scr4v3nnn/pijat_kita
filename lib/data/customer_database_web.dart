import 'customer_database.dart';
import 'customer_database_prefs.dart';

/// Membuat backend database untuk Flutter Web.
///
/// Data pelanggan disimpan di `localStorage` (lewat shared_preferences),
/// sehingga tetap ada setelah halaman di-refresh.
CustomerDatabaseBackend createCustomerDatabaseBackend() {
  return PrefsCustomerDatabase();
}
