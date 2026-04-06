import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../database/app_database.dart';
import '../../../../services/database_service.dart';

abstract class CustomerRepository {
  Future<List<Customer>> getAllCustomers();
  Stream<List<Customer>> watchCustomers();
  Future<void> addCustomer(CustomersCompanion customer);
  Future<void> updateCustomer(CustomersCompanion customer);
}

class CustomerRepositoryImpl implements CustomerRepository {
  final AppDatabase _db;
  CustomerRepositoryImpl(this._db);

  @override
  Future<List<Customer>> getAllCustomers() => _db.select(_db.customers).get();

  @override
  Stream<List<Customer>> watchCustomers() => _db.select(_db.customers).watch();

  @override
  Future<void> addCustomer(CustomersCompanion customer) => _db.into(_db.customers).insert(customer);

  @override
  Future<void> updateCustomer(CustomersCompanion customer) => _db.update(_db.customers).replace(customer);
}

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return CustomerRepositoryImpl(db);
});

final customersStreamProvider = StreamProvider<List<Customer>>((ref) {
  return ref.watch(customerRepositoryProvider).watchCustomers();
});
