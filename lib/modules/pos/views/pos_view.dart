import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:drift/drift.dart' hide Column;
import '../viewmodels/pos_viewmodel.dart';
import '../../../database/app_database.dart';
import '../../products/services/product_service.dart';
import '../../settings/viewmodels/app_settings_viewmodel.dart';
import '../../../services/database_service.dart';
import '../../../core/utils/icon_utils.dart';
import '../../../widgets/icon_picker.dart';
import 'package:uuid/uuid.dart';

class PosView extends ConsumerStatefulWidget {
  final String? tableId;
  const PosView({super.key, this.tableId});

  @override
  ConsumerState<PosView> createState() => _PosViewState();
}

class _PosViewState extends ConsumerState<PosView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.tableId != null) {
        ref.read(posViewModelProvider.notifier).setTable(widget.tableId);
      }
    });
  }

  void _showScanner(BuildContext context, PosViewModel viewModel) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          children: [
            AppBar(
              title: const Text('Scan Barcode'),
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            Expanded(
              child: MobileScanner(
                onDetect: (capture) {
                  final List<Barcode> barcodes = capture.barcodes;
                  for (final barcode in barcodes) {
                    if (barcode.rawValue != null) {
                      viewModel.scanBarcode(barcode.rawValue!);
                      Navigator.pop(context);
                      break;
                    }
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final posState = ref.watch(posViewModelProvider);
    final posViewModel = ref.read(posViewModelProvider.notifier);
    final productsStream = ref.watch(productsStreamProvider);
    final isGlassy = ref.watch(appSettingsProvider).isGlassyEffectEnabled;

    final isMobile = ResponsiveBreakpoints.of(context).isMobile;
    final isDesktop = ResponsiveBreakpoints.of(context).isDesktop;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(posState.tableId != null ? 'POS - Table ${posState.tableId}' : 'POS System',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: false,
        backgroundColor: isGlassy ? Colors.transparent : Theme.of(context).colorScheme.surface,
        elevation: 0,
        flexibleSpace: isGlassy 
          ? ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(color: Colors.transparent),
              ),
            )
          : null,
        actions: [
          IconButton(
            icon: const Icon(FontAwesomeIcons.barcode, size: 20),
            onPressed: () => _showScanner(context, posViewModel),
          ),
          IconButton(
            icon: const Icon(Icons.add_box_outlined),
            onPressed: () => _showAddProductDialog(context, ref),
            tooltip: 'Add Product',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (!isMobile) {
              return Row(
                children: [
                  // Product Grid (Main area)
                  Expanded(
                    flex: 7,
                    child: _ProductGridSection(
                      productsStream: productsStream,
                      posState: posState,
                      posViewModel: posViewModel,
                      isGlassy: isGlassy,
                    ),
                  ),
                  // Cart Section (Sidebar)
                  SizedBox(
                    width: isDesktop ? 450 : 360,
                    child: _CartSection(
                      posState: posState,
                      posViewModel: posViewModel,
                      isGlassy: isGlassy,
                    ),
                  ),
                ],
              );
            }

            // Mobile view
            return Column(
              children: [
                Expanded(
                  child: _ProductGridSection(
                    productsStream: productsStream,
                    posState: posState,
                    posViewModel: posViewModel,
                    isGlassy: isGlassy,
                  ),
                ),
                _MobileCartSummary(
                  posState: posState,
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (ctx) => SafeArea(
                        child: SizedBox(
                          height: MediaQuery.of(context).size.height * 0.9,
                          child: _CartSection(
                            posState: posState,
                            posViewModel: posViewModel,
                            isGlassy: isGlassy,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ProductGridSection extends ConsumerWidget {
  final AsyncValue<List<Product>> productsStream;
  final PosState posState;
  final PosViewModel posViewModel;
  final bool isGlassy;

  const _ProductGridSection({
    required this.productsStream,
    required this.posState,
    required this.posViewModel,
    this.isGlassy = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesStream = ref.watch(categoriesStreamProvider);

    return Column(
      children: [
        // Search and Filters
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search products...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surface,
                  ),
                  onChanged: posViewModel.updateSearchQuery,
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                icon: Icon(posState.isGridView ? FontAwesomeIcons.list : FontAwesomeIcons.borderAll),
                color: Theme.of(context).colorScheme.primary,
                onPressed: posViewModel.toggleViewMode,
              ),
            ],
          ),
        ),
        
        // Category Chips
        if (productsStream.hasValue) ...[
          Padding(
            padding: const EdgeInsets.only(left: 20.0, bottom: 16.0),
            child: SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: (categoriesStream.valueOrNull?.length ?? 0) + 2,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cats = categoriesStream.valueOrNull ?? [];
                  if (index == 0) {
                    return ChoiceChip(
                      avatar: const Icon(Icons.apps_outlined, size: 14),
                      label: const Text('All'),
                      selected: posState.selectedCategoryId == null,
                      onSelected: (_) => posViewModel.selectCategory(null),
                    );
                  }
                  if (index == cats.length + 1) {
                    return ActionChip(
                      label: const Text('+ Category'),
                      avatar: const Icon(Icons.add, size: 14),
                      onPressed: () => _showAddCategoryDialog(context, ref),
                    );
                  }
                  final cat = cats[index - 1];
                  return ChoiceChip(
                    avatar: Icon(IconUtils.getIcon(cat.icon), size: 12),
                    label: Text(cat.name),
                    selected: posState.selectedCategoryId == cat.id,
                    onSelected: (_) => posViewModel.selectCategory(cat.id),
                  );
                },
              ),
            ),
          ),
        ],

        Expanded(
          child: productsStream.when(
            data: (products) {
              final query = posState.searchQuery.toLowerCase();
              final filtered = products.where((p) {
                final matchName = p.name.toLowerCase().contains(query);
                final matchCat = posState.selectedCategoryId == null || p.categoryId == posState.selectedCategoryId;
                return matchName && matchCat;
              }).toList();

              if (filtered.isEmpty) return const Center(child: Text('No products found'));

              return LayoutBuilder(
                builder: (context, constraints) {
                  final gridCount = (constraints.maxWidth / 160).floor().clamp(2, 6);
                  
                  if (posState.isGridView) {
                    return GridView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: gridCount,
                        childAspectRatio: 0.8,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final p = filtered[index];
                        return _ProductCard(
                          product: p,
                          isGlassy: isGlassy,
                          onTap: (p.stockQuantity == 0) ? null : () => posViewModel.addToCart(p),
                        ).animate().fadeIn(duration: 350.ms, delay: (index * 40).ms).slideY(begin: 0.1);
                      },
                    );
                  }
                  
                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final p = filtered[index];
                      return _ProductListCard(
                        product: p,
                        isGlassy: isGlassy,
                        onTap: (p.stockQuantity == 0) ? null : () => posViewModel.addToCart(p),
                      ).animate().fadeIn(duration: 350.ms, delay: (index * 40).ms).slideX(begin: 0.05);
                    },
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
          ),
        ),
      ],
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Cart Section
// ──────────────────────────────────────────────────────────────────────────────
class _CartSection extends StatelessWidget {
  final PosState posState;
  final PosViewModel posViewModel;
  final bool isGlassy;

  const _CartSection({required this.posState, required this.posViewModel, this.isGlassy = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    final content = Container(
      decoration: BoxDecoration(
        color: isGlassy ? theme.colorScheme.surface.withOpacity(0.35) : theme.colorScheme.surface,
        border: Border(left: BorderSide(color: theme.colorScheme.outline.withOpacity(0.1))),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Current Order', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                if (posState.cart.isNotEmpty)
                  IconButton(onPressed: posViewModel.clearCart, icon: const Icon(Icons.delete_outline, color: Colors.red)),
              ],
            ),
          ),
          
          Expanded(
            child: posState.cart.isEmpty
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(FontAwesomeIcons.basketShopping, size: 50, color: theme.colorScheme.primary.withOpacity(0.3)), const SizedBox(height: 16), const Text('Empty cart')]))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: posState.cart.length,
                  itemBuilder: (context, index) {
                    final item = posState.cart[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Row(
                        children: [
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(item.product.name, style: const TextStyle(fontWeight: FontWeight.bold)), Text('\$${item.product.price.toStringAsFixed(2)}', style: TextStyle(color: theme.colorScheme.primary))])),
                          Container(
                            decoration: BoxDecoration(color: theme.colorScheme.onSurface.withOpacity(0.04), borderRadius: BorderRadius.circular(20)),
                            child: Row(
                              children: [
                                IconButton(icon: const Icon(Icons.remove, size: 14), onPressed: () => posViewModel.updateQuantity(item.product.id, item.quantity - 1)),
                                Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                IconButton(icon: const Icon(Icons.add, size: 14), onPressed: () => posViewModel.updateQuantity(item.product.id, item.quantity + 1)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text('\$${(item.product.price * item.quantity).toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w900)),
                        ],
                      ),
                    ).animate().fadeIn();
                  },
                ),
          ),
          
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isGlassy ? theme.colorScheme.surface.withOpacity(0.5) : theme.colorScheme.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
            ),
            child: Column(
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Total', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.normal)), Text('\$${posState.totalAmount.toStringAsFixed(2)}', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: theme.colorScheme.primary))]),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: posState.cart.isEmpty ? null : () => posViewModel.checkout('Cash'),
                    style: ElevatedButton.styleFrom(backgroundColor: theme.colorScheme.primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                    child: const Text('CHECKOUT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 1.5)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (isGlassy) {
      return ClipRRect(child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20), child: content));
    }
    return content;
  }
}

class _MobileCartSummary extends StatelessWidget {
  final PosState posState;
  final VoidCallback onPressed;
  const _MobileCartSummary({required this.posState, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    if (posState.cart.isEmpty) return const SizedBox.shrink();
    return InkWell(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Theme.of(context).primaryColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [Text('${posState.cart.length} Items', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), Text('Total: \$${posState.totalAmount.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white70))]),
            const Row(children: [Text('View Cart', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16)]),
          ],
        ),
      ),
    );
  }
}

// ── Re-using Helper Dialogs ──────────────────────────────────────────
void _showAddCategoryDialog(BuildContext context, WidgetRef ref) {
  final nameCtrl = TextEditingController();
  final theme = Theme.of(context);
  String? selectedIcon = 'tag';

  showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('New Category', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(controller: nameCtrl, autofocus: true, decoration: InputDecoration(hintText: 'Name')),
            const SizedBox(height: 24),
            const Text('Pick an Icon:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Center(
              child: InkWell(
                onTap: () async {
                  final icon = await showDialog<String>(context: context, builder: (context) => IconPicker(initialIcon: selectedIcon));
                  if (icon != null) setState(() => selectedIcon = icon);
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: theme.colorScheme.primary.withOpacity(0.08), borderRadius: BorderRadius.circular(16), border: Border.all(color: theme.colorScheme.primary.withOpacity(0.2))),
                  child: Column(
                    children: [
                      Icon(IconUtils.getIcon(selectedIcon), size: 32, color: theme.colorScheme.primary),
                      const SizedBox(height: 4),
                      Text(selectedIcon ?? 'tag', style: const TextStyle(fontSize: 10, color: Colors.grey)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () async {
            if (nameCtrl.text.trim().isEmpty) return;
            final db = ref.read(databaseProvider);
            await db.into(db.categories).insert(CategoriesCompanion.insert(id: const Uuid().v4(), name: nameCtrl.text.trim(), icon: Value(selectedIcon)));
            if (ctx.mounted) Navigator.pop(ctx);
          }, child: const Text('Add')),
        ],
      ),
    ),
  );
}

void _showAddProductDialog(BuildContext context, WidgetRef ref) {
  final nameCtrl = TextEditingController();
  final priceCtrl = TextEditingController();
  final stockCtrl = TextEditingController();
  final theme = Theme.of(context);
  showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (context, setState) {
        bool trackStock = false;
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('New Product', style: TextStyle(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(hintText: 'Name')),
              TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Price')),
              const SizedBox(height: 12),
              Row(children: [const Text('Track Stock'), Switch(value: trackStock, onChanged: (v) => setState(() => trackStock = v))]),
              if (trackStock) TextField(controller: stockCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Initial Stock')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(onPressed: () async {
              if (nameCtrl.text.trim().isEmpty) return;
              final p = double.tryParse(priceCtrl.text) ?? 0.0;
              final s = trackStock ? (int.tryParse(stockCtrl.text) ?? 0) : -1;
              final db = ref.read(databaseProvider);
              await db.into(db.products).insert(ProductsCompanion.insert(id: const Uuid().v4(), name: nameCtrl.text.trim(), price: p, costPrice: p * 0.6, stockQuantity: Value(s)));
              if (ctx.mounted) Navigator.pop(ctx);
            }, child: const Text('Add')),
          ],
        );
      }
    ),
  );
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;
  final bool isGlassy;
  const _ProductCard({required this.product, required this.onTap, this.isGlassy = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOutOfStock = product.stockQuantity == 0;
    return Opacity(
      opacity: isOutOfStock ? 0.5 : 1.0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            color: isGlassy ? theme.colorScheme.surface.withOpacity(0.4) : theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: theme.colorScheme.outline.withOpacity(0.05)),
          ),
          child: Column(
            children: [
              Expanded(child: Icon(FontAwesomeIcons.cube, color: theme.colorScheme.primary.withOpacity(0.4), size: 32)),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text('\$${product.price.toStringAsFixed(2)}', style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w900)),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductListCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;
  final bool isGlassy;
  const _ProductListCard({required this.product, required this.onTap, this.isGlassy = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isGlassy ? theme.colorScheme.surface.withOpacity(0.4) : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.colorScheme.outline.withOpacity(0.05)),
        ),
        child: Row(
          children: [
            Icon(FontAwesomeIcons.cube, color: theme.colorScheme.primary.withOpacity(0.4), size: 24),
            const SizedBox(width: 16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)), Text('\$${product.price.toStringAsFixed(2)}', style: TextStyle(color: theme.colorScheme.primary))])),
            const Icon(Icons.add_circle_outline),
          ],
        ),
      ),
    );
  }
}
