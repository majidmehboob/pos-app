import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../database/app_database.dart';
import '../../../../services/database_service.dart';

abstract class ExpenseRepository {
  Future<List<Expense>> getAllExpenses();
  Stream<List<Expense>> watchExpenses();
  Future<void> addExpense(ExpensesCompanion expense);
  Future<void> deleteExpense(String id);
}

class ExpenseRepositoryImpl implements ExpenseRepository {
  final AppDatabase _db;
  ExpenseRepositoryImpl(this._db);

  @override
  Future<List<Expense>> getAllExpenses() => _db.select(_db.expenses).get();

  @override
  Stream<List<Expense>> watchExpenses() => (_db.select(_db.expenses)..orderBy([(t) => OrderingTerm.desc(t.date)])).watch();

  @override
  Future<void> addExpense(ExpensesCompanion expense) => _db.into(_db.expenses).insert(expense);

  @override
  Future<void> deleteExpense(String id) => (_db.delete(_db.expenses)..where((t) => t.id.equals(id))).go();
}

final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return ExpenseRepositoryImpl(db);
});

final expensesStreamProvider = StreamProvider<List<Expense>>((ref) {
  return ref.watch(expenseRepositoryProvider).watchExpenses();
});
