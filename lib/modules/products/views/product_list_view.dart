import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../services/product_service.dart';
import '../../../../database/app_database.dart';
import '../../settings/viewmodels/app_settings_viewmodel.dart';

class ProductListView extends ConsumerWidget {
  const ProductListView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsStream = ref.watch(productsStreamProvider);
    final theme = Theme.of(context);
    final isGlassy = ref.watch(appSettingsProvider).isGlassyEffectEnabled;

    final isMobile = ResponsiveBreakpoints.of(context).isMobile;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Inventory Management', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: isGlassy ? Colors.transparent : theme.colorScheme.surface,
        flexibleSpace: isGlassy 
          ? ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(color: Colors.transparent),
              ),
            )
          : null,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: theme.colorScheme.primary.withOpacity(0.1), shape: BoxShape.circle),
                child: Icon(Icons.add, color: theme.colorScheme.primary),
              ),
              onPressed: () => context.push('/products/add'),
            ),
          ),
        ],
      ),
      body: productsStream.when(
        data: (products) {
          if (products.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(FontAwesomeIcons.boxesStacked, size: 80, color: theme.colorScheme.primary.withOpacity(0.2)),
                  const SizedBox(height: 24),
                  Text('No products in inventory', style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.5))),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => context.push('/products/add'),
                    icon: const Icon(Icons.add),
                    label: const Text('ADD FIRST PRODUCT'),
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  ),
                ],
              ),
            );
          }

          if (isMobile) {
            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: products.length,
              separatorBuilder: (context, index) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final product = products[index] as Product;
                return _InventoryItemCard(
                  product: product,
                  isGlassy: isGlassy,
                  onTap: () => context.push('/products/edit', extra: product),
                ).animate().fadeIn(duration: 400.ms, delay: (index * 50).ms).slideY(begin: 0.1);
              },
            );
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = (constraints.maxWidth / 320).floor().clamp(2, 6);
              
              return GridView.builder(
                padding: const EdgeInsets.all(24),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  childAspectRatio: 1.5,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: products.length,
                itemBuilder: (context, index) {
                  final product = products[index] as Product;
                  return _InventoryItemCard(
                    product: product,
                    isGlassy: isGlassy,
                    onTap: () => context.push('/products/edit', extra: product),
                  ).animate().fadeIn(duration: 400.ms, delay: (index * 50).ms).slideY(begin: 0.1);
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _InventoryItemCard extends StatelessWidget {
  final Product product;
  final bool isGlassy;
  final VoidCallback onTap;

  const _InventoryItemCard({required this.product, required this.isGlassy, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUnlimited = product.stockQuantity == -1;
    final isLowStock = !isUnlimited && product.stockQuantity > 0 && product.stockQuantity <= 5;
    final isOutOfStock = !isUnlimited && product.stockQuantity <= 0;

    final cardContent = Container(
      decoration: BoxDecoration(
        color: isGlassy ? theme.colorScheme.surface.withOpacity(0.4) : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.colorScheme.outline.withOpacity(0.08)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [theme.colorScheme.primary.withOpacity(0.15), theme.colorScheme.secondary.withOpacity(0.05)]),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(child: Icon(FontAwesomeIcons.cube, color: theme.colorScheme.primary.withOpacity(0.7), size: 24)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(product.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isUnlimited ? theme.colorScheme.primary.withOpacity(0.08) : (isOutOfStock ? theme.colorScheme.error.withOpacity(0.08) : (isLowStock ? Colors.orange.withOpacity(0.1) : Colors.green.withOpacity(0.08))),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(isUnlimited ? FontAwesomeIcons.infinity : (isOutOfStock ? Icons.error_outline : Icons.inventory_2_outlined), size: 10, color: isUnlimited ? theme.colorScheme.primary : (isOutOfStock ? theme.colorScheme.error : (isLowStock ? Colors.orange : Colors.green))),
                            const SizedBox(width: 4),
                            Text(isUnlimited ? 'Unlimited' : 'Stock: ${product.stockQuantity}', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isUnlimited ? theme.colorScheme.primary : (isOutOfStock ? theme.colorScheme.error : (isLowStock ? Colors.orange : Colors.green)))),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('\$${product.price.toStringAsFixed(2)}', style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 4),
                    const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (isGlassy) {
      return ClipRRect(borderRadius: BorderRadius.circular(18), child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12), child: cardContent));
    }
    return cardContent;
  }
}
