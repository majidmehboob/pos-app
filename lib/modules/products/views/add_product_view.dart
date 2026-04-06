import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../settings/viewmodels/app_settings_viewmodel.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:uuid/uuid.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../database/app_database.dart';
import '../services/product_service.dart';

class AddProductView extends ConsumerStatefulWidget {
  final Product? product; // Optional product for editing

  const AddProductView({super.key, this.product});

  @override
  ConsumerState<AddProductView> createState() => _AddProductViewState();
}

class _AddProductViewState extends ConsumerState<AddProductView>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _costCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();
  final _barcodeCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  bool _trackStock = false;
  bool _isSaving = false;
  String? _selectedCategoryId;

  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();

    // Initialize with existing product data if editing
    if (widget.product != null) {
      final p = widget.product!;
      _nameCtrl.text = p.name;
      _priceCtrl.text = p.price.toString();
      _costCtrl.text = p.costPrice.toString();
      _barcodeCtrl.text = p.barcode ?? '';
      _selectedCategoryId = p.categoryId;
      
      if (p.stockQuantity == -1) {
        _trackStock = false;
        _stockCtrl.text = '';
      } else {
        _trackStock = true;
        _stockCtrl.text = p.stockQuantity.toString();
      }
    }
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _costCtrl.dispose();
    _stockCtrl.dispose();
    _barcodeCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final repository = ref.read(productRepositoryProvider);
    final isEditing = widget.product != null;

    final companion = ProductsCompanion(
      id: Value(isEditing ? widget.product!.id : const Uuid().v4()),
      name: Value(_nameCtrl.text.trim()),
      price: Value(double.tryParse(_priceCtrl.text) ?? 0),
      costPrice: Value(double.tryParse(_costCtrl.text) ?? 0),
      stockQuantity: Value(_trackStock
          ? int.tryParse(_stockCtrl.text) ?? 0
          : -1),
      barcode: Value(_barcodeCtrl.text.isEmpty ? null : _barcodeCtrl.text),
      categoryId: Value(_selectedCategoryId),
      updatedAt: Value(DateTime.now()),
      createdAt: isEditing ? const Value.absent() : Value(DateTime.now()),
    );

    if (isEditing) {
      await repository.updateProduct(companion);
    } else {
      await repository.addProduct(companion);
    }

    if (mounted) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEditing ? 'Product updated successfully!' : 'Product saved successfully!'),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categoriesStream = ref.watch(categoriesStreamProvider);
    final isEditing = widget.product != null;

    final appSettings = ref.watch(appSettingsProvider);
    final isGlassy = appSettings.isGlassyEffectEnabled;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Product' : 'Add Product', style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: false,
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
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: FadeTransition(
            opacity: _fadeAnim,
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Stack(
                        children: [
                          Container(
                            width: 110, height: 110,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              gradient: LinearGradient(colors: [theme.colorScheme.primary.withOpacity(0.25), theme.colorScheme.secondary.withOpacity(0.15)]),
                            ),
                            child: Center(child: Icon(FontAwesomeIcons.cube, size: 44, color: theme.colorScheme.primary.withOpacity(0.6))),
                          ),
                          Positioned(bottom: 0, right: 0, child: Container(width: 32, height: 32, decoration: BoxDecoration(color: theme.colorScheme.primary, shape: BoxShape.circle), child: Icon(Icons.camera_alt_outlined, color: theme.colorScheme.onPrimary, size: 16))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 36),

                    _SectionLabel(label: 'Basic Information'),
                    const SizedBox(height: 16),
                    _ModernField(label: 'Product Name', hint: 'e.g. Coffee Latte', controller: _nameCtrl, icon: FontAwesomeIcons.tag, required: true, validator: (v) => v == null || v.trim().isEmpty ? 'Name is required' : null),
                    const SizedBox(height: 16),
                    _ModernField(label: 'Description', hint: 'Short description (optional)', controller: _descCtrl, icon: FontAwesomeIcons.alignLeft, maxLines: 2),
                    const SizedBox(height: 16),

                    _buildCategoryPicker(theme, categoriesStream),
                    const SizedBox(height: 32),

                    _SectionLabel(label: 'Pricing'),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: _ModernField(label: 'Selling Price *', hint: '0.00', controller: _priceCtrl, icon: FontAwesomeIcons.dollarSign, keyboardType: const TextInputType.numberWithOptions(decimal: true), inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))], required: true, validator: (v) => v == null || v.isEmpty ? 'Required' : null)),
                        const SizedBox(width: 16),
                        Expanded(child: _ModernField(label: 'Cost Price', hint: '0.00', controller: _costCtrl, icon: FontAwesomeIcons.receipt, keyboardType: const TextInputType.numberWithOptions(decimal: true), inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))])),
                      ],
                    ),
                    const SizedBox(height: 32),

                    _SectionLabel(label: 'Stock & Inventory'),
                    const SizedBox(height: 16),
                    _buildStockToggle(theme),
                    const SizedBox(height: 16),

                    AnimatedSize(
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOut,
                      child: _trackStock
                          ? Column(children: [_ModernField(label: 'Stock Quantity', hint: '0', controller: _stockCtrl, icon: FontAwesomeIcons.cubes, keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly]), const SizedBox(height: 16)])
                          : Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: theme.colorScheme.primary.withOpacity(0.08), borderRadius: BorderRadius.circular(16), border: Border.all(color: theme.colorScheme.primary.withOpacity(0.2))), child: Row(children: [Icon(FontAwesomeIcons.infinity, size: 16, color: theme.colorScheme.primary), const SizedBox(width: 10), Text('Unlimited stock — no tracking', style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w600))])),
                    ),

                    _ModernField(label: 'Barcode', hint: 'Scan or type barcode', controller: _barcodeCtrl, icon: FontAwesomeIcons.barcode, suffix: Icon(Icons.qr_code_scanner, color: theme.colorScheme.primary)),
                    const SizedBox(height: 48),

                    SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _save,
                        style: ElevatedButton.styleFrom(padding: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), elevation: 8, shadowColor: theme.colorScheme.primary.withOpacity(0.4), backgroundColor: Colors.transparent),
                        child: Ink(
                          decoration: BoxDecoration(gradient: LinearGradient(colors: [theme.colorScheme.primary, theme.colorScheme.primary.withOpacity(0.8)]), borderRadius: BorderRadius.circular(20)),
                          child: Center(
                            child: _isSaving
                                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                                : Row(mainAxisSize: MainAxisSize.min, children: [Icon(isEditing ? FontAwesomeIcons.penToSquare : FontAwesomeIcons.floppyDisk, color: theme.colorScheme.onPrimary, size: 18), const SizedBox(width: 10), Text(isEditing ? 'Update Product' : 'Save Product', style: TextStyle(color: theme.colorScheme.onPrimary, fontSize: 17, fontWeight: FontWeight.bold))]),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStockToggle(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: _trackStock ? theme.colorScheme.primary.withOpacity(0.08) : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _trackStock ? theme.colorScheme.primary.withOpacity(0.3) : theme.colorScheme.outline.withOpacity(0.15)),
      ),
      child: Row(
        children: [
          Container(width: 40, height: 40, decoration: BoxDecoration(color: _trackStock ? theme.colorScheme.primary : theme.colorScheme.onSurface.withOpacity(0.06), borderRadius: BorderRadius.circular(12)), child: Center(child: Icon(FontAwesomeIcons.warehouse, size: 16, color: _trackStock ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface.withOpacity(0.4)))),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Track Stock', style: TextStyle(fontWeight: FontWeight.w600, color: _trackStock ? theme.colorScheme.primary : theme.colorScheme.onSurface)), Text(_trackStock ? 'Stock will be tracked and decremented on sale' : 'Sales are unlimited — no stock limit', style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurface.withOpacity(0.55)))])),
          Switch(value: _trackStock, onChanged: (v) => setState(() => _trackStock = v), activeColor: theme.colorScheme.primary),
        ],
      ),
    );
  }

  Widget _buildCategoryPicker(ThemeData theme, AsyncValue<List<Category>> categoriesStream) {
    final categories = categoriesStream.valueOrNull ?? [];
    if (categories.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Category', style: TextStyle(fontWeight: FontWeight.w600, color: theme.colorScheme.onSurface.withOpacity(0.7), fontSize: 13)),
        const SizedBox(height: 8),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length + 1,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              if (index == 0) {
                return ChoiceChip(label: const Text('None'), selected: _selectedCategoryId == null, onSelected: (_) => setState(() => _selectedCategoryId = null));
              }
              final cat = categories[index - 1];
              return ChoiceChip(label: Text(cat.name), selected: _selectedCategoryId == cat.id, onSelected: (_) => setState(() => _selectedCategoryId = cat.id));
            },
          ),
        ),
      ],
    );
  }
}

class _ModernField extends StatelessWidget {
  final String label, hint;
  final TextEditingController controller;
  final IconData icon;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool required;
  final String? Function(String?)? validator;
  final int maxLines;
  final Widget? suffix;

  const _ModernField({required this.label, required this.hint, required this.controller, required this.icon, this.keyboardType, this.inputFormatters, this.required = false, this.validator, this.maxLines = 1, this.suffix});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: required ? '$label *' : label,
        hintText: hint,
        prefixIcon: Padding(padding: const EdgeInsets.all(14), child: Icon(icon, size: 16, color: theme.colorScheme.primary)),
        suffixIcon: suffix,
        filled: true,
        fillColor: theme.colorScheme.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: theme.colorScheme.outline.withOpacity(0.12))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: theme.colorScheme.primary, width: 1.5)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: theme.colorScheme.error, width: 1.5)),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(children: [Container(width: 4, height: 20, decoration: BoxDecoration(color: theme.colorScheme.primary, borderRadius: BorderRadius.circular(4))), const SizedBox(width: 10), Text(label, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: theme.colorScheme.onSurface))]);
  }
}
