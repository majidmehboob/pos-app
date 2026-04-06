import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:image_picker/image_picker.dart';

enum ReceiptElement {
  logo,
  storeName,
  address,
  phone,
  dateTime,
  itemsTable,
  subtotal,
  tax,
  discount,
  total,
  footerMessage,
  qrCode
}

enum LogoType { text, image }

class ReceiptSettings {
  final double pageSize; // 58.0 or 80.0
  final int fontSize; // 1, 2, 3 (Thermal Printer scale)
  final bool isBold;
  final List<ReceiptElement> elementOrder;
  final Map<ReceiptElement, bool> enabledElements;
  final String footerMessage;
  final String? qrData;
  final LogoType logoType;
  final String logoText;
  final String? logoPath;

  ReceiptSettings({
    this.pageSize = 58.0,
    this.fontSize = 1,
    this.isBold = false,
    this.elementOrder = ReceiptElement.values,
    this.enabledElements = const {
      ReceiptElement.logo: false,
      ReceiptElement.storeName: true,
      ReceiptElement.address: true,
      ReceiptElement.phone: true,
      ReceiptElement.dateTime: true,
      ReceiptElement.itemsTable: true,
      ReceiptElement.subtotal: true,
      ReceiptElement.tax: true,
      ReceiptElement.discount: true,
      ReceiptElement.total: true,
      ReceiptElement.footerMessage: true,
      ReceiptElement.qrCode: false,
    },
    this.footerMessage = "Thank you for shopping!",
    this.qrData,
    this.logoType = LogoType.text,
    this.logoText = "MY STORE",
    this.logoPath,
  });

  ReceiptSettings copyWith({
    double? pageSize,
    int? fontSize,
    bool? isBold,
    List<ReceiptElement>? elementOrder,
    Map<ReceiptElement, bool>? enabledElements,
    String? footerMessage,
    String? qrData,
    LogoType? logoType,
    String? logoText,
    String? logoPath,
  }) {
    return ReceiptSettings(
      pageSize: pageSize ?? this.pageSize,
      fontSize: fontSize ?? this.fontSize,
      isBold: isBold ?? this.isBold,
      elementOrder: elementOrder ?? this.elementOrder,
      enabledElements: enabledElements ?? this.enabledElements,
      footerMessage: footerMessage ?? this.footerMessage,
      qrData: qrData ?? this.qrData,
      logoType: logoType ?? this.logoType,
      logoText: logoText ?? this.logoText,
      logoPath: logoPath ?? this.logoPath,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pageSize': pageSize,
      'fontSize': fontSize,
      'isBold': isBold,
      'elementOrder': elementOrder.map((e) => e.index).toList(),
      'enabledElements': enabledElements.map((k, v) => MapEntry(k.index.toString(), v)),
      'footerMessage': footerMessage,
      'qrData': qrData,
      'logoType': logoType.index,
      'logoText': logoText,
      'logoPath': logoPath,
    };
  }

  factory ReceiptSettings.fromMap(Map<String, dynamic> map) {
    LogoType safeLogoType = LogoType.text;
    if (map['logoType'] != null) {
      final index = map['logoType'] as int;
      if (index >= 0 && index < LogoType.values.length) {
        safeLogoType = LogoType.values[index];
      }
    }

    return ReceiptSettings(
      pageSize: (map['pageSize'] as num?)?.toDouble() ?? 58.0,
      fontSize: (map['fontSize'] as num?)?.toInt() ?? 1,
      isBold: map['isBold'] as bool? ?? false,
      elementOrder: (map['elementOrder'] as List?)
              ?.map((i) => ReceiptElement.values[i as int])
              .toList() ??
          ReceiptElement.values,
      enabledElements: (map['enabledElements'] as Map?)?.map(
            (k, v) => MapEntry(ReceiptElement.values[int.parse(k.toString())], v as bool),
          ) ??
          {
            ReceiptElement.logo: false,
            ReceiptElement.storeName: true,
            ReceiptElement.address: true,
            ReceiptElement.phone: true,
            ReceiptElement.dateTime: true,
            ReceiptElement.itemsTable: true,
            ReceiptElement.subtotal: true,
            ReceiptElement.tax: true,
            ReceiptElement.discount: true,
            ReceiptElement.total: true,
            ReceiptElement.footerMessage: true,
            ReceiptElement.qrCode: false,
          },
      footerMessage: map['footerMessage'] as String? ?? "Thank you for shopping!",
      qrData: map['qrData'] as String?,
      logoType: safeLogoType,
      logoText: map['logoText'] as String? ?? "MY STORE",
      logoPath: map['logoPath'] as String?,
    );
  }

  String toJson() => json.encode(toMap());

  factory ReceiptSettings.fromJson(String source) => ReceiptSettings.fromMap(json.decode(source));
}

class ReceiptSettingsNotifier extends StateNotifier<ReceiptSettings> {
  ReceiptSettingsNotifier() : super(ReceiptSettings()) {
    _loadSettings();
  }

  static const _key = 'receipt_settings';

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_key);
    if (json != null) {
      state = ReceiptSettings.fromJson(json);
    }
  }

  Future<void> updateSettings(ReceiptSettings settings) async {
    state = settings;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, settings.toJson());
  }

  void toggleElement(ReceiptElement element, bool enabled) {
    final newEnabled = Map<ReceiptElement, bool>.from(state.enabledElements);
    newEnabled[element] = enabled;
    updateSettings(state.copyWith(enabledElements: newEnabled));
  }

  void reorderElements(int oldIndex, int newIndex) {
    final newList = List<ReceiptElement>.from(state.elementOrder);
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    final item = newList.removeAt(oldIndex);
    newList.insert(newIndex, item);
    updateSettings(state.copyWith(elementOrder: newList));
  }

  Future<void> importLogo() async {
    final picker = ImagePicker();
    // Reduce size during picking
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 200, // Small size for thermal printer
      maxHeight: 200,
      imageQuality: 80,
    );

    if (image != null) {
      final directory = await getApplicationDocumentsDirectory();
      final String fileName = 'receipt_logo.png';
      final String localPath = p.join(directory.path, fileName);

      // Ensure directory exists (though it should)
      final File localImage = File(localPath);
      if (await localImage.exists()) {
        await localImage.delete();
      }
      
      // Store in local "db" (file system) - overwriting
      await File(image.path).copy(localPath);

      // Update state with the permanent local path
      await updateSettings(state.copyWith(
        logoType: LogoType.image,
        logoPath: localPath,
      ));
    }
  }
}

final receiptSettingsProvider = StateNotifierProvider<ReceiptSettingsNotifier, ReceiptSettings>((ref) {
  return ReceiptSettingsNotifier();
});
