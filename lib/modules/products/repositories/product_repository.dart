import 'package:drift/drift.dart';
import '../../../../database/app_database.dart';

abstract class ProductRepository {
  Future<List<Product>> getAllProducts();
  Future<List<Product>> getProductsByCategory(String categoryId);
  Future<Product?> getProductByBarcode(String barcode);
  Future<void> addProduct(ProductsCompanion product);
  Future<void> updateProduct(ProductsCompanion product);
  Future<void> deleteProduct(String id);
  Stream<List<Product>> watchProducts();
  Stream<List<Category>> watchCategories();
  Future<List<Category>> getAllCategories();
  Future<void> addCategory(CategoriesCompanion category);
}

class ProductRepositoryImpl implements ProductRepository {
  final AppDatabase _db;

  ProductRepositoryImpl(this._db);

  @override
  Future<List<Product>> getAllProducts() => _db.select(_db.products).get();

  @override
  Future<List<Product>> getProductsByCategory(String categoryId) {
    return (_db.select(_db.products)..where((t) => t.categoryId.equals(categoryId))).get();
  }

  @override
  Future<Product?> getProductByBarcode(String barcode) {
    return (_db.select(_db.products)..where((t) => t.barcode.equals(barcode))).getSingleOrNull();
  }

  @override
  Future<void> addProduct(ProductsCompanion product) => _db.into(_db.products).insert(product);

  @override
  Future<void> updateProduct(ProductsCompanion product) => _db.update(_db.products).replace(product);

  @override
  Future<void> deleteProduct(String id) => (_db.delete(_db.products)..where((t) => t.id.equals(id))).go();

  @override
  Stream<List<Product>> watchProducts() => _db.select(_db.products).watch();

  @override
  Stream<List<Category>> watchCategories() => _db.select(_db.categories).watch();

  @override
  Future<List<Category>> getAllCategories() => _db.select(_db.categories).get();

  @override
  Future<void> addCategory(CategoriesCompanion category) => _db.into(_db.categories).insert(category);
}
