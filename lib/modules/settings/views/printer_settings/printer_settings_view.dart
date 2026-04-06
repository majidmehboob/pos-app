import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import '../../../../services/printer_service.dart';

class PrinterSettingsView extends ConsumerStatefulWidget {
  const PrinterSettingsView({super.key});

  @override
  ConsumerState<PrinterSettingsView> createState() => _PrinterSettingsViewState();
}

class _PrinterSettingsViewState extends ConsumerState<PrinterSettingsView> {
  @override
  void initState() {
    super.initState();
    // Initial scan for printers
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(printerServiceProvider.notifier).scanForDevices();
    });
  }

  @override
  Widget build(BuildContext context) {
    final printerState = ref.watch(printerServiceProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Printer Settings'),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(printerServiceProvider.notifier).scanForDevices(),
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            _buildConnectionStatus(printerState, theme),
            const SizedBox(height: 24),
            Text('Available Devices', style: theme.textTheme.titleLarge),
            const Divider(),
            _buildDeviceList(printerState, theme),
          ],
        ),
      ),
    );
  }

  Widget _buildConnectionStatus(PrinterState printerState, ThemeData theme) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  printerState.isConnected ? Icons.check_circle : Icons.cancel,
                  color: printerState.isConnected ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 12),
                Text(
                  printerState.isConnected ? 'Connected' : 'Disconnected',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            if (printerState.connectedDevice != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text('Device: ${printerState.connectedDevice!.name}'),
              ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: printerState.isConnected
                    ? () => ref.read(printerServiceProvider.notifier).disconnect()
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.error,
                  foregroundColor: theme.colorScheme.onError,
                ),
                child: const Text('Disconnect'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceList(PrinterState printerState, ThemeData theme) {
    if (printerState.isScanning) {
      return const Center(child: Padding(padding: EdgeInsets.all(24.0), child: CircularProgressIndicator()));
    }

    if (printerState.availableDevices.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 48.0),
          child: Text('No Bluetooth printers found. Pull to refresh.'),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: printerState.availableDevices.length,
      itemBuilder: (context, index) {
        final device = printerState.availableDevices[index];
        final isConnecting = printerState.connectingDevice?.address == device.address;
        
        return ListTile(
          leading: const Icon(Icons.print_outlined),
          title: Text(device.name ?? 'Unknown Device'),
          subtitle: Text(device.address ?? 'No address'),
          onTap: () => ref.read(printerServiceProvider.notifier).connect(device),
          trailing: isConnecting
              ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
              : null,
        );
      },
    );
  }
}
