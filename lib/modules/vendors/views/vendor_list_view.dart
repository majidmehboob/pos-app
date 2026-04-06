import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../services/vendor_service.dart';
import '../../../../database/app_database.dart';
import '../../../../widgets/pos_card.dart';

class VendorListView extends ConsumerWidget {
  const VendorListView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vendorsStream = ref.watch(vendorsStreamProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vendor Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.group_add_outlined),
            onPressed: () => context.push('/vendors/add'),
          ),
        ],
      ),
      body: vendorsStream.when(
        data: (vendors) {
          if (vendors.isEmpty) {
            return const Center(child: Text('No vendors found'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: vendors.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final vendor = vendors[index];
              return PosCard(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.tertiaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.business, color: theme.colorScheme.tertiary),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            vendor.name,
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          if (vendor.contactPerson != null)
                            Text(
                              'Contact: ${vendor.contactPerson}',
                              style: theme.textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                    if (vendor.phone != null)
                      IconButton(
                        icon: const Icon(Icons.phone, size: 20),
                        onPressed: () {},
                      ),
                  ],
                ),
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
