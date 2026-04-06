import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../products/services/product_service.dart';
import '../../../../database/app_database.dart';
import '../../../../widgets/pos_card.dart';

class InventoryView extends ConsumerWidget {
  const InventoryView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsStream = ref.watch(productsStreamProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Inventory Tracking')),
      body: productsStream.when(
        data: (products) {
          final lowStockProducts = products.where((p) => p.stockQuantity < 10).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _InventoryStatCard(
                title: 'Total Items in Stock',
                value: products.fold(0, (sum, p) => sum + p.stockQuantity).toString(),
                icon: Icons.inventory_2,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 16),
              _InventoryStatCard(
                title: 'Low Stock Alerts',
                value: lowStockProducts.length.toString(),
                icon: Icons.warning_amber_rounded,
                color: Colors.orange,
              ),
              const SizedBox(height: 24),
              const Text(
                'Low Stock Items',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              if (lowStockProducts.isEmpty)
                const Center(child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Text('All products are well stocked!'),
                ))
              else
                ...lowStockProducts.map((product) => PosCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Current Stock: ${product.stockQuantity}'),
                    trailing: TextButton(
                      onPressed: () => context.push('/products'),
                      child: const Text('Update'),
                    ),
                  ),
                )),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _InventoryStatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _InventoryStatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return PosCard(
      color: color.withOpacity(0.1),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withOpacity(0.2), shape: BoxShape.circle),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
            ],
          ),
        ],
      ),
    );
  }
}
