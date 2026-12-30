import 'customer_database.dart';

/// Membuat backend database untuk Flutter Web.
CustomerDatabaseBackend createCustomerDatabaseBackend() {
  return MemoryCustomerDatabase();
}
