import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../modules/products/repositories/product_repository.dart';
import '../modules/products/services/product_service.dart';
import '../database/app_database.dart';

abstract class BarcodeService {
  Future<Product?> processBarcode(String barcode);
  void generateBarcode(String data);
}

class MobileBarcodeService implements BarcodeService {
  final ProductRepository _productRepository;

  MobileBarcodeService(this._productRepository);

  @override
  Future<Product?> processBarcode(String barcode) async {
    return await _productRepository.getProductByBarcode(barcode);
  }

  @override
  void generateBarcode(String data) {
    // Implement barcode generation if needed (e.g. for printing labels)
  }
}

final barcodeServiceProvider = Provider<BarcodeService>((ref) {
  final repository = ref.watch(productRepositoryProvider);
  return MobileBarcodeService(repository);
});
