import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../viewmodels/receipt_settings_viewmodel.dart';
import '../../../modules/settings/viewmodels/app_settings_viewmodel.dart';
import '../../../../services/printer_service.dart';
import '../../../../widgets/pos_card.dart';
import '../../../../widgets/pos_button.dart';

class ReceiptCustomizationView extends ConsumerStatefulWidget {
  const ReceiptCustomizationView({super.key});

  @override
  ConsumerState<ReceiptCustomizationView> createState() => _ReceiptCustomizationViewState();
}

class _ReceiptCustomizationViewState extends ConsumerState<ReceiptCustomizationView> {
  bool _isPreviewVisible = false;

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(receiptSettingsProvider);
    final notifier = ref.read(receiptSettingsProvider.notifier);
    final isGlassy = ref.watch(appSettingsProvider).isGlassyEffectEnabled;
    final theme = Theme.of(context);
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Receipt Customization'),
        actions: [
          if (isMobile)
            IconButton(
              icon: Icon(_isPreviewVisible ? Icons.edit : Icons.remove_red_eye),
              onPressed: () => setState(() => _isPreviewVisible = !_isPreviewVisible),
              tooltip: _isPreviewVisible ? 'Hide Preview' : 'Show Preview',
            ),
          IconButton(
            icon: const Icon(Icons.print),
            onPressed: () => _printTestReceipt(context, ref, settings),
            tooltip: 'Print Test Receipt',
          ),
        ],
      ),
      body: Stack(
        children: [
          // Main Settings Panel
          AnimatedPositioned(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOutExpo,
            left: (isMobile && _isPreviewVisible) ? -MediaQuery.of(context).size.width * 0.8 : 0,
            right: (isMobile && _isPreviewVisible) ? MediaQuery.of(context).size.width * 0.8 : (isMobile ? 0 : MediaQuery.of(context).size.width * 0.4),
            top: 0,
            bottom: 0,
            child: _buildSettingsPanel(context, settings, notifier, theme, isGlassy),
          ),

          // Sliding / Sticky Preview Panel
          AnimatedPositioned(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOutExpo,
            left: isMobile ? (_isPreviewVisible ? MediaQuery.of(context).size.width * 0.2 : MediaQuery.of(context).size.width) : MediaQuery.of(context).size.width * 0.6,
            right: 0,
            top: 0,
            bottom: 0,
            child: _buildPreviewPanel(context, settings, theme, isGlassy, isMobile),
          ),
        ],
      ),
      floatingActionButton: isMobile ? FloatingActionButton.extended(
        onPressed: () => setState(() => _isPreviewVisible = !_isPreviewVisible),
        icon: Icon(_isPreviewVisible ? Icons.edit : Icons.remove_red_eye),
        label: Text(_isPreviewVisible ? 'Back to Editor' : 'View Preview'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ).animate().scale() : null,
    );
  }

  Widget _buildSettingsPanel(BuildContext context, ReceiptSettings settings, ReceiptSettingsNotifier notifier, ThemeData theme, bool isGlassy) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        _SectionHeader(title: 'Brand Identity', icon: Icons.palette_outlined),
        PosCard(
          isGlassy: isGlassy,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Logo Mode', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              SegmentedButton<LogoType>(
                segments: const [
                  ButtonSegment(value: LogoType.text, label: Text('Text'), icon: Icon(Icons.title_rounded)),
                  ButtonSegment(value: LogoType.image, label: Text('Image'), icon: Icon(Icons.image_rounded)),
                ],
                selected: {settings.logoType},
                onSelectionChanged: (val) => notifier.updateSettings(settings.copyWith(logoType: val.first)),
              ),
              const SizedBox(height: 20),
              if (settings.logoType == LogoType.text)
                TextField(
                  decoration: InputDecoration(
                    labelText: 'Store Display Name',
                    hintText: 'e.g. My Premium POS',
                    filled: true,
                    fillColor: theme.colorScheme.surface.withOpacity(0.05),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    prefixIcon: const Icon(Icons.storefront_rounded),
                  ),
                  onChanged: (val) => notifier.updateSettings(settings.copyWith(logoText: val)),
                  controller: TextEditingController(text: settings.logoText)..selection = TextSelection.collapsed(offset: settings.logoText.length),
                )
              else
                Center(
                  child: Column(
                    children: [
                      if (settings.logoPath != null && File(settings.logoPath!).existsSync())
                        Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            border: Border.all(color: theme.colorScheme.outline.withOpacity(0.2)),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(File(settings.logoPath!), height: 60, fit: BoxFit.contain),
                          ),
                        ),
                      PosButton(
                        label: settings.logoPath == null ? 'IMPORT LOGO' : 'CHANGE LOGO',
                        icon: Icons.upload_file_rounded,
                        onPressed: () => notifier.importLogo(),
                        isFullWidth: false,
                        type: PosButtonType.secondary,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(height: 32),
        _SectionHeader(title: 'Print Dimensions & Typography', icon: Icons.text_fields_rounded),
        PosCard(
          isGlassy: isGlassy,
          child: Column(
            children: [
              _ModernRow(
                label: 'Paper Width',
                icon: Icons.straighten_rounded,
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<double>(
                    value: settings.pageSize,
                    onChanged: (val) => notifier.updateSettings(settings.copyWith(pageSize: val)),
                    items: const [
                      DropdownMenuItem(value: 58.0, child: Text('Standard (58mm)')),
                      DropdownMenuItem(value: 80.0, child: Text('Large (80mm)')),
                    ],
                  ),
                ),
              ),
              const Divider(height: 24),
              _ModernRow(
                label: 'Base Font Size',
                icon: Icons.format_size_rounded,
                child: Row(
                  children: [1, 2, 3].map((size) => Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: ChoiceChip(
                      label: Text('Scale x$size'),
                      selected: settings.fontSize == size,
                      onSelected: (selected) => notifier.updateSettings(settings.copyWith(fontSize: size)),
                      selectedColor: theme.colorScheme.primaryContainer,
                    ),
                  )).toList(),
                ),
              ),
              const Divider(height: 24),
              SwitchListTile(
                title: const Text('Apply Bold Globally'),
                secondary: const Icon(Icons.format_bold_rounded),
                value: settings.isBold,
                onChanged: (val) => notifier.updateSettings(settings.copyWith(isBold: val)),
                contentPadding: EdgeInsets.zero,
              ),
            ],
          ),
        ),

        const SizedBox(height: 32),
        _SectionHeader(title: 'Live Arrangement', icon: Icons.reorder_rounded),
        Text('Drag and drop elements here to change their print order.', style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
        const SizedBox(height: 12),
        PosCard(
          isGlassy: isGlassy,
          padding: EdgeInsets.zero,
          child: ReorderableListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: 8),
            onReorder: notifier.reorderElements,
            children: settings.elementOrder.map((e) {
              return SwitchListTile(
                key: ValueKey(e),
                title: Text(_getElementName(e)),
                secondary: const Icon(Icons.drag_handle_rounded, color: Colors.grey),
                value: settings.enabledElements[e] ?? false,
                onChanged: (val) => notifier.toggleElement(e, val ?? false),
                controlAffinity: ListTileControlAffinity.trailing,
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 32),
        _SectionHeader(title: 'Footer Details', icon: Icons.notes_rounded),
        PosCard(
          isGlassy: isGlassy,
          child: Column(
            children: [
              TextField(
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Custom Thank You Message',
                  filled: true,
                  fillColor: theme.colorScheme.surface.withOpacity(0.05),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
                onChanged: (val) => notifier.updateSettings(settings.copyWith(footerMessage: val)),
                controller: TextEditingController(text: settings.footerMessage)..selection = TextSelection.collapsed(offset: settings.footerMessage.length),
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: InputDecoration(
                  labelText: 'QR Code (URL or Text)',
                  prefixIcon: const Icon(Icons.qr_code_rounded),
                  filled: true,
                  fillColor: theme.colorScheme.surface.withOpacity(0.05),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
                onChanged: (val) => notifier.updateSettings(settings.copyWith(qrData: val)),
                controller: TextEditingController(text: settings.qrData ?? "")..selection = TextSelection.collapsed(offset: settings.qrData?.length ?? 0),
              ),
            ],
          ),
        ),
        const SizedBox(height: 100), // Space for FAB
      ],
    );
  }

  Widget _buildPreviewPanel(BuildContext context, ReceiptSettings settings, ThemeData theme, bool isGlassy, bool isMobile) {
    return Container(
      decoration: BoxDecoration(
        color: theme.brightness == Brightness.light ? Colors.grey[100] : Colors.grey[900],
        border: isMobile ? null : Border(left: BorderSide(color: theme.colorScheme.outline.withOpacity(0.1))),
      ),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
          child: Column(
            children: [
              Text('LIVE PRINT PREVIEW', style: theme.textTheme.labelSmall?.copyWith(letterSpacing: 2, fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
              const SizedBox(height: 24),
              // The "Paper" container
              Container(
                width: settings.pageSize * 4.5, // Responsive to 58/80mm scale
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 30, offset: const Offset(0, 15)),
                  ],
                ),
                child: Column(
                  children: [
                    // Torn edge top
                    CustomPaint(painter: _TornEdgePainter(), child: const SizedBox(height: 12, width: double.infinity)),
                    
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                      child: Column(
                        children: settings.elementOrder.where((e) => settings.enabledElements[e] == true).map((e) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            child: _ReceiptPreviewElement(element: e, settings: settings),
                          );
                        }).toList(),
                      ),
                    ),
                    
                    // Torn edge bottom
                    Transform.rotate(angle: 3.14159, child: CustomPaint(painter: _TornEdgePainter(), child: const SizedBox(height: 12, width: double.infinity))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate(target: (isMobile && !_isPreviewVisible) ? 0 : 1).fadeIn().slideX(begin: 1, end: 0);
  }

  Future<void> _printTestReceipt(BuildContext context, WidgetRef ref, ReceiptSettings settings) async {
    final printer = ref.read(printerServiceProvider.notifier);
    final isConnected = ref.read(printerServiceProvider).isConnected;

    if (!isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please connect a printer first in Printer Settings')));
      return;
    }

    // Dummy Order Data for testing
    final testOrder = {
      'store_name': settings.logoText,
      'address': 'Test Avenue 42, Tech City',
      'phone': '+1 555-123-4567',
      'items': [
        {'name': 'Double Cheeseburger', 'price': 12.50},
        {'name': 'Crispy French Fries', 'price': 4.50},
        {'name': 'Ice Cold Cola (L)', 'price': 3.00},
      ],
      'subtotal': 20.00,
      'discount': 0.00,
      'tax': 2.00,
      'total': 22.00,
    };

    await printer.printReceipt(testOrder, settings);
  }

  String _getElementName(ReceiptElement element) {
    switch (element) {
      case ReceiptElement.logo: return 'Store Logo (Image)';
      case ReceiptElement.storeName: return 'Store Brand Name';
      case ReceiptElement.address: return 'Address Info';
      case ReceiptElement.phone: return 'Phone Contact';
      case ReceiptElement.dateTime: return 'Date & Time Stamp';
      case ReceiptElement.itemsTable: return 'Items & Prices List';
      case ReceiptElement.subtotal: return 'Order Subtotal';
      case ReceiptElement.tax: return 'Tax Details';
      case ReceiptElement.discount: return 'Discount Calculations';
      case ReceiptElement.total: return 'Final Order Total';
      case ReceiptElement.footerMessage: return 'Custom Footer Message';
      case ReceiptElement.qrCode: return 'Dynamic QR Code';
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  const _SectionHeader({required this.title, required this.icon});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0, left: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
        ],
      ),
    );
  }
}

class _ModernRow extends StatelessWidget {
  final String label;
  final IconData icon;
  final Widget child;
  const _ModernRow({required this.label, required this.icon, required this.child});
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: Colors.grey),
            const SizedBox(width: 12),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          ],
        ),
        child
      ],
    );
  }
}

class _ReceiptPreviewElement extends StatelessWidget {
  final ReceiptElement element;
  final ReceiptSettings settings;

  const _ReceiptPreviewElement({required this.element, required this.settings});

  @override
  Widget build(BuildContext context) {
    final baseSize = settings.pageSize == 80.0 ? 10.0 : 8.0;
    final style = TextStyle(
      fontSize: baseSize * settings.fontSize,
      fontWeight: settings.isBold ? FontWeight.bold : FontWeight.normal,
      color: Colors.black,
      fontFamily: 'monospace',
      height: 1.2,
    );

    switch (element) {
      case ReceiptElement.logo:
        if (settings.logoType == LogoType.image && settings.logoPath != null) {
          final file = File(settings.logoPath!);
          if (file.existsSync()) return Image.file(file, height: 50 * settings.fontSize.toDouble());
        }
        return const SizedBox.shrink();
      case ReceiptElement.storeName:
        return Text(settings.logoText, 
          textAlign: TextAlign.center,
          style: style.copyWith(fontSize: style.fontSize! + 4, fontWeight: FontWeight.w900));
      case ReceiptElement.address:
        return Text("Test Avenue 42, Tech City", textAlign: TextAlign.center, style: style.copyWith(fontSize: style.fontSize! - 1));
      case ReceiptElement.dateTime:
        return Text(DateTime.now().toString().substring(0, 19), textAlign: TextAlign.center, style: style.copyWith(fontSize: style.fontSize! - 1));
      case ReceiptElement.itemsTable:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          child: Column(
            children: [
              _PaperDivider(style: style),
              _itemRow("Double Cheese", "12.50", style),
              _itemRow("French Fries", "4.50", style),
              _itemRow("Cola (L)", "3.00", style),
              _PaperDivider(style: style),
            ],
          ),
        );
      case ReceiptElement.total:
        return Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween, 
            children: [
              Text("TOTAL", style: style.copyWith(fontWeight: FontWeight.w900, fontSize: style.fontSize! + 2)), 
              Text("20.00", style: style.copyWith(fontWeight: FontWeight.w900, fontSize: style.fontSize! + 2)),
            ]
          ),
        );
      case ReceiptElement.footerMessage:
        return Padding(
          padding: const EdgeInsets.only(top: 24.0),
          child: Text(settings.footerMessage, style: style, textAlign: TextAlign.center),
        );
      case ReceiptElement.qrCode:
        return const Padding(
          padding: EdgeInsets.only(top: 24.0),
          child: Center(child: Icon(Icons.qr_code_2_rounded, size: 60, color: Colors.black)),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _itemRow(String name, String price, TextStyle style) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(name, style: style), Text(price, style: style)]),
    );
  }
}

class _PaperDivider extends StatelessWidget {
  final TextStyle style;
  const _PaperDivider({required this.style});
  @override
  Widget build(BuildContext context) {
    return Text("-".padRight(32, "-"), style: style.copyWith(color: Colors.grey[400]));
  }
}

class _TornEdgePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    var paint = Paint()..color = Colors.white..style = PaintingStyle.fill;
    var path = Path();
    path.moveTo(0, size.height);
    
    double x = 0;
    double y = size.height;
    double step = 8;
    
    while (x < size.width) {
      x += step;
      y = (y == size.height) ? 0 : size.height;
      path.lineTo(x, y);
    }
    
    path.lineTo(size.width, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
