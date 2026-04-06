import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/table_service.dart';
import '../../../../database/app_database.dart';
import 'package:drift/drift.dart' as drift;
import 'package:go_router/go_router.dart';
import '../../../widgets/pos_dialog.dart';

class TableOverviewView extends ConsumerWidget {
  const TableOverviewView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tablesAsync = ref.watch(tablesStreamProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Table Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddTableDialog(context, ref),
          ),
        ],
      ),
      body: tablesAsync.when(
        data: (tables) {
          if (tables.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.table_restaurant, size: 64, color: theme.disabledColor),
                  const SizedBox(height: 16),
                  const Text('No tables added yet'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => _showAddTableDialog(context, ref),
                    child: const Text('Add First Table'),
                  ),
                ],
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.1,
            ),
            itemCount: tables.length,
            itemBuilder: (context, index) {
              final table = tables[index];
              return _TableCard(table: table);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  void _showAddTableDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    final capacityController = TextEditingController();

    PosDialog.show(
      context: context,
      title: 'New Table',
      icon: Icons.table_restaurant_outlined,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: nameController,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Table Name',
              hintText: 'e.g. Table 5',
              border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: capacityController,
            decoration: const InputDecoration(
              labelText: 'Capacity',
              hintText: 'Number of seats',
              border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
            ),
            keyboardType: TextInputType.number,
          ),
        ],
      ),
      actions: [
        PosDialogAction(
          label: 'Cancel',
          onPressed: () => Navigator.pop(context),
        ),
        PosDialogAction(
          label: 'Add Table',
          isPrimary: true,
          onPressed: () {
            if (nameController.text.isNotEmpty) {
              final id = DateTime.now().millisecondsSinceEpoch.toString();
              final companion = RestaurantTablesCompanion(
                id: drift.Value(id),
                name: drift.Value(nameController.text),
                capacity: drift.Value(int.tryParse(capacityController.text)),
                status: const drift.Value('available'),
              );
              ref.read(tableRepositoryProvider).addTable(companion);
              Navigator.pop(context);
            }
          },
        ),
      ],
    );
  }
}

class _TableCard extends ConsumerWidget {
  final RestaurantTable table;
  const _TableCard({required this.table});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final statusColor = _getStatusColor(table.status, theme);
    final ordersAsync = ref.watch(tableOrdersProvider(table.id));

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => _showTableDetails(context, ref, table),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.table_restaurant, color: statusColor, size: 32),
              ),
              const SizedBox(height: 8),
              Text(
                table.name,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                table.status.toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              ordersAsync.when(
                data: (orders) {
                  final activeOrders = orders.where((o) => o.status != 'completed' && o.status != 'cancelled').length;
                  if (activeOrders > 0) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$activeOrders Active Order(s)',
                        style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onErrorContainer),
                      ),
                    );
                  }
                  return Text(
                    'Capacity: ${table.capacity ?? 'N/A'}',
                    style: theme.textTheme.bodySmall,
                  );
                },
                loading: () => const SizedBox(height: 12, width: 12, child: CircularProgressIndicator(strokeWidth: 2)),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn().scale();
  }

  Color _getStatusColor(String status, ThemeData theme) {
    switch (status.toLowerCase()) {
      case 'available':
        return Colors.green;
      case 'occupied':
        return Colors.orange;
      case 'reserved':
        return Colors.blue;
      default:
        return theme.disabledColor;
    }
  }

  void _showTableDetails(BuildContext context, WidgetRef ref, RestaurantTable table) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => _TableDetailsSheet(table: table),
    );
  }
}

class _TableDetailsSheet extends ConsumerWidget {
  final RestaurantTable table;
  const _TableDetailsSheet({required this.table});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ordersAsync = ref.watch(tableOrdersProvider(table.id));

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) => ListView(
        controller: scrollController,
        padding: const EdgeInsets.all(24),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(table.name, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                  Text('Status: ${table.status.toUpperCase()}', style: theme.textTheme.bodyMedium),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: () {
                  // Edit logic
                },
              ),
            ],
          ),
          const Divider(height: 32),
          Text('Orders History', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ordersAsync.when(
            data: (orders) {
              if (orders.isEmpty) {
                return const Center(child: Text('No orders yet for this table'));
              }
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final order = orders[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Order #${order.id.substring(0, 8)}'),
                    subtitle: Text('${order.orderDate.toString().split('.')[0]}'),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('\$${order.totalAmount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text(order.status, style: TextStyle(color: _getOrderStatusColor(order.status))),
                      ],
                    ),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, __) => Text('Error loading orders: $err'),
          ),
          const SizedBox(height: 24),
          if (table.status == 'available')
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                context.push('/pos?tableId=${table.id}');
              },
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text('Start New Order'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
        ],
      ),
    );
  }

  Color _getOrderStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
