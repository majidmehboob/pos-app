import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'app_database.g.dart';

// Tables
class Products extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get categoryId => text().nullable().references(Categories, #id)();
  RealColumn get price => real()();
  RealColumn get costPrice => real()();
  IntColumn get stockQuantity => integer().withDefault(const Constant(0))();
  TextColumn get barcode => text().nullable()();
  TextColumn get imageUrl => text().nullable()();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get icon => text().nullable()();
  IntColumn get color => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Orders extends Table {
  TextColumn get id => text()();
  DateTimeColumn get orderDate => dateTime().withDefault(currentDateAndTime)();
  RealColumn get totalAmount => real()();
  RealColumn get taxAmount => real()();
  RealColumn get discountAmount => real()();
  TextColumn get paymentMethod => text()(); // cash, card, etc.
  TextColumn get status => text()(); // pending, completed, cancelled
  TextColumn get customerId => text().nullable().references(Customers, #id)();
  TextColumn get employeeId => text().nullable()();
  TextColumn get tableId => text().nullable().references(RestaurantTables, #id)();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class RestaurantTables extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get status => text().withDefault(const Constant('available'))(); // available, occupied, reserved
  IntColumn get capacity => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class OrderItems extends Table {
  TextColumn get id => text()();
  TextColumn get orderId => text().references(Orders, #id)();
  TextColumn get productId => text().references(Products, #id)();
  IntColumn get quantity => integer()();
  RealColumn get unitPrice => real()();
  RealColumn get subtotal => real()();

  @override
  Set<Column> get primaryKey => {id};
}

class Customers extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get phone => text().nullable()();
  TextColumn get email => text().nullable()();
  RealColumn get loyaltyPoints => real().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

class Vendors extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get contactPerson => text().nullable()();
  TextColumn get phone => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Expenses extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  RealColumn get amount => real()();
  TextColumn get category => text()();
  DateTimeColumn get date => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Employee')
class EmployeesTable extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get role => text()();
  TextColumn get phone => text().nullable()();
  TextColumn get email => text().nullable()();
  TextColumn get pin => text().nullable()(); // 4-digit PIN for login
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Cafe')
class CafesTable extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get address => text().nullable()();
  TextColumn get phone => text().nullable()();
  TextColumn get logoUrl => text().nullable()();
  BoolColumn get isSetupComplete => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class SyncQueue extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get action => text()(); // CREATE, UPDATE, DELETE
  TextColumn get targetTable => text()();
  TextColumn get payload => text()(); // JSON string
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(tables: [
  Products,
  Categories,
  Orders,
  OrderItems,
  Customers,
  Vendors,
  Expenses,
  EmployeesTable,
  RestaurantTables,
  SyncQueue,
  CafesTable,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onUpgrade: (migrator, from, to) async {
        if (from < 2) {
          await migrator.addColumn(orders, orders.tableId);
          await migrator.createTable(restaurantTables);
        }
        if (from < 3) {
          // If from v2, verify restaurantTables exists
          try { await migrator.createTable(restaurantTables); } catch (_) {}
        }
        if (from < 4) {
          // Add Employees table if missing
          try { await migrator.createTable(employeesTable); } catch (_) {}
        }
        if (from < 5) {
          // Add PIN column to Employees
          try { await migrator.addColumn(employeesTable, employeesTable.pin); } catch (_) {}
          // Add Cafe table
          try { await migrator.createTable(cafesTable); } catch (_) {}
        }
      },
      beforeOpen: (details) async {
        // Ensure all tables are created on fresh start
        if (details.wasCreated) {
          // No additional logic needed, drift handles this
        }
      },
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'pos.sqlite'));
    return NativeDatabase(file);
  });
}
