import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../database/app_database.dart';
import '../../products/repositories/product_repository.dart';
import '../../products/services/product_service.dart';
import '../models/cart_item.dart';
import 'package:uuid/uuid.dart';
import '../../../services/sync_service.dart';
import '../../../services/database_service.dart';
import '../../../services/printer_service.dart';
import '../../../services/barcode_service.dart';
import '../../settings/viewmodels/receipt_settings_viewmodel.dart';
import 'package:drift/drift.dart';

class PosState {
  final List<CartItem> cart;
  final String? selectedCategoryId;
  final String? tableId;
  final String searchQuery;
  final bool isProcessing;
  final bool isGridView;
  final bool isLandscape;

  PosState({
    this.cart = const [],
    this.selectedCategoryId,
    this.tableId,
    this.searchQuery = '',
    this.isProcessing = false,
    this.isGridView = true,
    this.isLandscape = false,
  });

  double get totalAmount => cart.fold(0, (sum, item) => sum + item.subtotal);

  PosState copyWith({
    List<CartItem>? cart,
    String? selectedCategoryId,
    bool clearCategory = false,
    String? tableId,
    String? searchQuery,
    bool? isProcessing,
    bool? isGridView,
    bool? isLandscape,
  }) {
    return PosState(
      cart: cart ?? this.cart,
      selectedCategoryId: clearCategory ? null : (selectedCategoryId ?? this.selectedCategoryId),
      tableId: tableId ?? this.tableId,
      searchQuery: searchQuery ?? this.searchQuery,
      isProcessing: isProcessing ?? this.isProcessing,
      isGridView: isGridView ?? this.isGridView,
      isLandscape: isLandscape ?? this.isLandscape,
    );
  }
}

class PosViewModel extends StateNotifier<PosState> {
  // ... rest of the fields
  final ProductRepository _productRepository;
  final SyncService _syncService;
  final PrinterServiceNotifier _printerService;
  final BarcodeService _barcodeService;
  final ReceiptSettings _receiptSettings;
  final AppDatabase _db;

  PosViewModel(
    this._productRepository,
    this._syncService,
    this._printerService,
    this._barcodeService,
    this._receiptSettings,
    this._db,
  ) : super(PosState());

  void addToCart(Product product) {
    final existingIndex = state.cart.indexWhere((item) => item.product.id == product.id);
    if (existingIndex != -1) {
      final updatedCart = List<CartItem>.from(state.cart);
      updatedCart[existingIndex] = updatedCart[existingIndex].copyWith(
        quantity: updatedCart[existingIndex].quantity + 1,
      );
      state = state.copyWith(cart: updatedCart);
    } else {
      state = state.copyWith(cart: [...state.cart, CartItem(product: product)]);
    }
  }

  void removeFromCart(String productId) {
    state = state.copyWith(
      cart: state.cart.where((item) => item.product.id != productId).toList(),
    );
  }

  void updateQuantity(String productId, int quantity) {
    if (quantity <= 0) {
      removeFromCart(productId);
      return;
    }
    final updatedCart = state.cart.map((item) {
      if (item.product.id == productId) {
        return item.copyWith(quantity: quantity);
      }
      return item;
    }).toList();
    state = state.copyWith(cart: updatedCart);
  }

  void selectCategory(String? categoryId) {
    if (categoryId == null) {
      state = state.copyWith(clearCategory: true);
    } else {
      state = state.copyWith(selectedCategoryId: categoryId, clearCategory: false);
    }
  }

  void setTable(String? tableId) {
    state = state.copyWith(tableId: tableId);
  }

  void updateSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void clearCart() {
    state = state.copyWith(cart: []);
  }

  void toggleViewMode() {
    state = state.copyWith(isGridView: !state.isGridView);
  }

  void toggleOrientation() {
    state = state.copyWith(isLandscape: !state.isLandscape);
  }

  Future<void> scanBarcode(String code) async {
    final product = await _barcodeService.processBarcode(code);
    if (product != null) {
      addToCart(product);
    }
  }

  Future<void> checkout(String paymentMethod) async {
    if (state.cart.isEmpty) return;
    
    state = state.copyWith(isProcessing: true);
    
    final orderId = const Uuid().v4();
    final now = DateTime.now();
    
    // ... same database logic as before
    final orderCompanion = OrdersCompanion(
      id: Value(orderId),
      orderDate: Value(now),
      totalAmount: Value(state.totalAmount),
      taxAmount: Value(0.0),
      discountAmount: Value(0.0),
      paymentMethod: Value(paymentMethod),
      status: Value('completed'),
      tableId: Value(state.tableId),
    );
    
    await _db.into(_db.orders).insert(orderCompanion);

    // If there's a table, update its status to occupied (or keep as is if we want more complex logic)
    if (state.tableId != null) {
      await (_db.update(_db.restaurantTables)..where((t) => t.id.equals(state.tableId!)))
        .write(const RestaurantTablesCompanion(status: Value('occupied')));
    }
    
    for (var item in state.cart) {
      await _db.into(_db.orderItems).insert(OrderItemsCompanion(
        id: Value(const Uuid().v4()),
        orderId: Value(orderId),
        productId: Value(item.product.id),
        quantity: Value(item.quantity),
        unitPrice: Value(item.product.price),
        subtotal: Value(item.subtotal),
      ));
      
      if (item.product.stockQuantity != -1) {
        await (_db.update(_db.products)..where((t) => t.id.equals(item.product.id)))
          .write(ProductsCompanion(
            stockQuantity: Value(item.product.stockQuantity - item.quantity),
            updatedAt: Value(now),
          ));
      } else {
        await (_db.update(_db.products)..where((t) => t.id.equals(item.product.id)))
          .write(ProductsCompanion(
            updatedAt: Value(now),
          ));
      }
    }

    // Printer Integration
    try {
      await _printerService.printReceipt({
        'address': 'Main Street 123',
        'total': state.totalAmount,
        'items': state.cart.map((item) => {
          'name': item.product.name,
          'price': item.product.price * item.quantity,
        }).toList(),
      }, _receiptSettings);
    } catch (e) {
      // Print failed but order is saved
    }
    
    // 3. Add to Sync Queue
    await _syncService.addToQueue('CREATE', 'Orders', {
      'id': orderId,
      'date': now.toIso8601String(),
      'total': state.totalAmount,
      'paymentMethod': paymentMethod,
      'items': state.cart.map((item) => {
        'productId': item.product.id,
        'quantity': item.quantity,
        'price': item.product.price,
      }).toList(),
    });
    
    state = state.copyWith(isProcessing: false, cart: [], tableId: null);
  }
}

final posViewModelProvider = StateNotifierProvider<PosViewModel, PosState>((ref) {
  final repository = ref.watch(productRepositoryProvider);
  final syncService = ref.watch(syncServiceProvider);
  final printerService = ref.watch(printerServiceProvider.notifier);
  final barcodeService = ref.watch(barcodeServiceProvider);
  final receiptSettings = ref.watch(receiptSettingsProvider);
  final db = ref.watch(databaseProvider);
  return PosViewModel(repository, syncService, printerService, barcodeService, receiptSettings, db);
});
