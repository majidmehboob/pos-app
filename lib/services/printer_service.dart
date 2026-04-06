import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../modules/settings/viewmodels/receipt_settings_viewmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PrinterState {
  final List<BluetoothDevice> availableDevices;
  final BluetoothDevice? connectedDevice;
  final BluetoothDevice? connectingDevice;
  final bool isScanning;
  final bool isConnected;

  PrinterState({
    this.availableDevices = const [],
    this.connectedDevice,
    this.connectingDevice,
    this.isScanning = false,
    this.isConnected = false,
  });

  PrinterState copyWith({
    List<BluetoothDevice>? availableDevices,
    BluetoothDevice? connectedDevice,
    BluetoothDevice? connectingDevice,
    bool? isScanning,
    bool? isConnected,
    bool clearConnectingDevice = false,
  }) {
    return PrinterState(
      availableDevices: availableDevices ?? this.availableDevices,
      connectedDevice: connectedDevice ?? this.connectedDevice,
      connectingDevice: clearConnectingDevice ? null : (connectingDevice ?? this.connectingDevice),
      isScanning: isScanning ?? this.isScanning,
      isConnected: isConnected ?? this.isConnected,
    );
  }
}

class PrinterServiceNotifier extends StateNotifier<PrinterState> {
  final BlueThermalPrinter _printer = BlueThermalPrinter.instance;
  static const _savedPrinterAddressKey = 'saved_printer_address';

  PrinterServiceNotifier() : super(PrinterState()) {
    _init();
  }

  Future<void> _init() async {
    _printer.onStateChanged().listen((state) {
      switch (state) {
        case BlueThermalPrinter.CONNECTED:
          this.state = this.state.copyWith(isConnected: true, clearConnectingDevice: true);
          break;
        case BlueThermalPrinter.DISCONNECTED:
          this.state = this.state.copyWith(isConnected: false, connectedDevice: null);
          break;
        default:
          break;
      }
    });

    await scanForDevices();
    await _tryConnectSavedDevice();
  }

  Future<void> scanForDevices() async {
    state = state.copyWith(isScanning: true);
    try {
      final devices = await _printer.getBondedDevices();
      state = state.copyWith(availableDevices: devices, isScanning: false);
    } catch (e) {
      state = state.copyWith(isScanning: false);
    }
  }

  Future<void> _tryConnectSavedDevice() async {
    final prefs = await SharedPreferences.getInstance();
    final savedAddress = prefs.getString(_savedPrinterAddressKey);
    
    if (savedAddress != null && state.availableDevices.isNotEmpty) {
      try {
        final device = state.availableDevices.firstWhere((d) => d.address == savedAddress);
        await connect(device);
      } catch (e) {
        // Device not found in bonded list
      }
    }
  }

  Future<void> connect(BluetoothDevice device) async {
    state = state.copyWith(connectingDevice: device);
    try {
      final isConnected = await _printer.isConnected;
      if (isConnected == true) {
        await _printer.disconnect();
      }
      await _printer.connect(device);
      
      // Save for auto-connect
      final prefs = await SharedPreferences.getInstance();
      if (device.address != null) {
        await prefs.setString(_savedPrinterAddressKey, device.address!);
      }
      
      state = state.copyWith(connectedDevice: device, isConnected: true, clearConnectingDevice: true);
    } catch (e) {
      state = state.copyWith(clearConnectingDevice: true);
    }
  }

  Future<void> disconnect() async {
    try {
      await _printer.disconnect();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_savedPrinterAddressKey);
      state = state.copyWith(isConnected: false, connectedDevice: null);
    } catch (e) {
      // Handle error
    }
  }

  Future<void> printReceipt(Map<String, dynamic> orderData, ReceiptSettings settings) async {
    bool? connected = await _printer.isConnected;
    if (connected != true) return;

    final int size = settings.fontSize; // 0, 1, 2, 3
    final int weight = settings.isBold ? 1 : 0;

    for (var element in settings.elementOrder) {
      if (!(settings.enabledElements[element] ?? false)) continue;

      switch (element) {
        case ReceiptElement.logo:
          if (settings.logoType == LogoType.image && settings.logoPath != null) {
            await _printer.printImage(settings.logoPath!);
          }
          break;
        case ReceiptElement.storeName:
          _printer.printCustom(settings.logoText, size + 1, 1);
          break;
        case ReceiptElement.address:
          _printer.printCustom(orderData['address'] ?? "", size, 1);
          break;
        case ReceiptElement.phone:
          if (orderData['phone'] != null) {
            _printer.printCustom("Tel: ${orderData['phone']}", size, 1);
          }
          break;
        case ReceiptElement.dateTime:
          _printer.printCustom(DateTime.now().toString().substring(0, 16), size, 1);
          break;
        case ReceiptElement.itemsTable:
          _printer.write("--------------------------------\n");
          List<dynamic> items = orderData['items'] ?? [];
          for (var item in items) {
            _printer.printLeftRight(item['name'], item['price'].toString(), size);
          }
          _printer.write("--------------------------------\n");
          break;
        case ReceiptElement.subtotal:
          _printer.printLeftRight("Subtotal", orderData['subtotal']?.toString() ?? "0.00", size);
          break;
        case ReceiptElement.total:
          _printer.printLeftRight("TOTAL", orderData['total'].toString(), size + 1);
          break;
        case ReceiptElement.footerMessage:
          _printer.printNewLine();
          _printer.printCustom(settings.footerMessage, size, 1);
          break;
        case ReceiptElement.qrCode:
          if (settings.qrData != null) {
            _printer.printQRcode(settings.qrData!, 200, 200, 1);
          }
          break;
        default:
          break;
      }
    }

    _printer.printNewLine();
    _printer.printNewLine();
    _printer.paperCut();
  }
}

final printerServiceProvider = StateNotifierProvider<PrinterServiceNotifier, PrinterState>((ref) {
  return PrinterServiceNotifier();
});
