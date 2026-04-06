import 'package:drift/drift.dart';
import '../../database/app_database.dart';

abstract class AuthRepository {
  Future<Cafe?> getCafe();
  Future<void> saveCafe(CafesTableCompanion cafe);
  Future<Employee?> verifyPin(String pin);
  Future<void> createInitialAdmin(EmployeesTableCompanion admin);
}

class AuthRepositoryImpl implements AuthRepository {
  final AppDatabase _db;
  AuthRepositoryImpl(this._db);

  @override
  Future<Cafe?> getCafe() async {
    return await _db.select(_db.cafesTable).getSingleOrNull();
  }

  @override
  Future<void> saveCafe(CafesTableCompanion cafe) async {
    await _db.into(_db.cafesTable).insertOnConflictUpdate(cafe);
  }

  @override
  Future<Employee?> verifyPin(String pin) async {
    return await (_db.select(_db.employeesTable)..where((t) => t.pin.equals(pin))).getSingleOrNull();
  }

  @override
  Future<void> createInitialAdmin(EmployeesTableCompanion admin) async {
    await _db.into(_db.employeesTable).insert(admin);
  }
}
