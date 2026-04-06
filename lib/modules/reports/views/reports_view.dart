import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../orders/services/order_service.dart';
import '../../../../database/app_database.dart';
import '../../../../widgets/pos_card.dart';

class ReportsView extends ConsumerWidget {
  const ReportsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersStream = ref.watch(ordersStreamProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Sales Reports')),
      body: ordersStream.when(
        data: (orders) {
          final now = DateTime.now();
          final todayOrders = orders.where((o) => 
            o.orderDate.year == now.year && 
            o.orderDate.month == now.month && 
            o.orderDate.day == now.day
          ).toList();

          final totalSales = todayOrders.fold(0.0, (sum, o) => sum + o.totalAmount);
          final cashSales = todayOrders.where((o) => o.paymentMethod.toLowerCase() == 'cash')
                                      .fold(0.0, (sum, o) => sum + o.totalAmount);
          final cardSales = todayOrders.where((o) => o.paymentMethod.toLowerCase() == 'card')
                                      .fold(0.0, (sum, o) => sum + o.totalAmount);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              PosCard(
                color: theme.colorScheme.primary,
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Text(
                      'TODAY\'S TOTAL SALES',
                      style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '\$${totalSales.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: PosCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Icon(Icons.money, color: Colors.green),
                          const SizedBox(height: 8),
                          const Text('CASH'),
                          Text(
                            '\$${cashSales.toStringAsFixed(2)}',
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: PosCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Icon(Icons.credit_card, color: Colors.blue),
                          const SizedBox(height: 8),
                          const Text('CARD'),
                          Text(
                            '\$${cardSales.toStringAsFixed(2)}',
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'Recent Transactions',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ...todayOrders.take(5).map((order) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Order #${order.id.substring(0, 5)}'),
                subtitle: Text(DateFormat('HH:mm').format(order.orderDate)),
                trailing: Text(
                  '\$${order.totalAmount.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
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
