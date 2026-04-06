import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../database/app_database.dart';
import '../../../../services/database_service.dart';

abstract class EmployeeRepository {
  Future<List<Employee>> getAllEmployees();
  Stream<List<Employee>> watchEmployees();
  Future<void> addEmployee(EmployeesTableCompanion employee);
  Future<void> updateEmployee(EmployeesTableCompanion employee);
  Future<void> deleteEmployee(String id);
}

class EmployeeRepositoryImpl implements EmployeeRepository {
  final AppDatabase _db;
  EmployeeRepositoryImpl(this._db);

  @override
  Future<List<Employee>> getAllEmployees() => _db.select(_db.employeesTable).get();

  @override
  Stream<List<Employee>> watchEmployees() => _db.select(_db.employeesTable).watch();

  @override
  Future<void> addEmployee(EmployeesTableCompanion employee) => _db.into(_db.employeesTable).insert(employee);

  @override
  Future<void> updateEmployee(EmployeesTableCompanion employee) => _db.update(_db.employeesTable).replace(employee);

  @override
  Future<void> deleteEmployee(String id) => (_db.delete(_db.employeesTable)..where((t) => t.id.equals(id))).go();
}

final employeeRepositoryProvider = Provider<EmployeeRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return EmployeeRepositoryImpl(db);
});

final employeesStreamProvider = StreamProvider<List<Employee>>((ref) {
  return ref.watch(employeeRepositoryProvider).watchEmployees();
});
