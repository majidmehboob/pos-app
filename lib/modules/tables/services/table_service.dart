import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../database/app_database.dart';
import '../../../../services/database_service.dart';

abstract class TableRepository {
  Future<List<RestaurantTable>> getAllTables();
  Stream<List<RestaurantTable>> watchTables();
  Future<void> addTable(RestaurantTablesCompanion table);
  Future<void> updateTable(RestaurantTablesCompanion table);
  Future<void> deleteTable(String id);
  Future<List<Order>> getOrdersForTable(String tableId);
  Stream<List<Order>> watchOrdersForTable(String tableId);
}

class TableRepositoryImpl implements TableRepository {
  final AppDatabase _db;
  TableRepositoryImpl(this._db);

  @override
  Future<List<RestaurantTable>> getAllTables() => _db.select(_db.restaurantTables).get();

  @override
  Stream<List<RestaurantTable>> watchTables() => _db.select(_db.restaurantTables).watch();

  @override
  Future<void> addTable(RestaurantTablesCompanion table) => _db.into(_db.restaurantTables).insert(table);

  @override
  Future<void> updateTable(RestaurantTablesCompanion table) => _db.update(_db.restaurantTables).replace(table);

  @override
  Future<void> deleteTable(String id) => (_db.delete(_db.restaurantTables)..where((t) => t.id.equals(id))).go();

  @override
  Future<List<Order>> getOrdersForTable(String tableId) {
    return (_db.select(_db.orders)..where((t) => t.tableId.equals(tableId))).get();
  }

  @override
  Stream<List<Order>> watchOrdersForTable(String tableId) {
    return (_db.select(_db.orders)..where((t) => t.tableId.equals(tableId))).watch();
  }
}

final tableRepositoryProvider = Provider<TableRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return TableRepositoryImpl(db);
});

final tablesStreamProvider = StreamProvider<List<RestaurantTable>>((ref) {
  return ref.watch(tableRepositoryProvider).watchTables();
});

final tableOrdersProvider = StreamProvider.family<List<Order>, String>((ref, tableId) {
  return ref.watch(tableRepositoryProvider).watchOrdersForTable(tableId);
});
