import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import '../../../../services/database_service.dart';
import '../../../../database/app_database.dart';

final ordersStreamProvider = StreamProvider<List<Order>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.orders)..orderBy([(t) => OrderingTerm.desc(t.orderDate)])).watch();
});

final orderItemsProvider = FutureProvider.family<List<OrderItem>, String>((ref, orderId) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.orderItems)..where((t) => t.orderId.equals(orderId))).get();
});
