import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../database/app_database.dart';
import '../../../../services/database_service.dart';

abstract class VendorRepository {
  Future<List<Vendor>> getAllVendors();
  Stream<List<Vendor>> watchVendors();
  Future<void> addVendor(VendorsCompanion vendor);
  Future<void> updateVendor(VendorsCompanion vendor);
}

class VendorRepositoryImpl implements VendorRepository {
  final AppDatabase _db;
  VendorRepositoryImpl(this._db);

  @override
  Future<List<Vendor>> getAllVendors() => _db.select(_db.vendors).get();

  @override
  Stream<List<Vendor>> watchVendors() => _db.select(_db.vendors).watch();

  @override
  Future<void> addVendor(VendorsCompanion vendor) => _db.into(_db.vendors).insert(vendor);

  @override
  Future<void> updateVendor(VendorsCompanion vendor) => _db.update(_db.vendors).replace(vendor);
}

final vendorRepositoryProvider = Provider<VendorRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return VendorRepositoryImpl(db);
});

final vendorsStreamProvider = StreamProvider<List<Vendor>>((ref) {
  return ref.watch(vendorRepositoryProvider).watchVendors();
});
