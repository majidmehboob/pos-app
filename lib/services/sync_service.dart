import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import 'database_service.dart';

abstract class SyncService {
  Future<void> addToQueue(String action, String targetTable, Map<String, dynamic> payload);
  Future<void> processQueue();
}

class OfflineFirstSyncService implements SyncService {
  final AppDatabase _db;

  OfflineFirstSyncService(this._db);

  @override
  Future<void> addToQueue(String action, String targetTable, Map<String, dynamic> payload) async {
    await _db.into(_db.syncQueue).insert(SyncQueueCompanion(
      action: Value(action),
      targetTable: Value(targetTable),
      payload: Value(jsonEncode(payload)),
    ));
  }

  @override
  Future<void> processQueue() async {
    final queueItems = await _db.select(_db.syncQueue).get();
    
    for (var item in queueItems) {
      try {
        // Logic to send to backend API
        // bool success = await api.sync(item.action, item.tableName, jsonDecode(item.payload));
        // if (success) {
        //   await (_db.delete(_db.syncQueue)..where((t) => t.id.equals(item.id))).go();
        // }
      } catch (e) {
        // Log error and continue with next item
      }
    }
  }
}

final syncServiceProvider = Provider<SyncService>((ref) {
  final db = ref.watch(databaseProvider);
  return OfflineFirstSyncService(db);
});
