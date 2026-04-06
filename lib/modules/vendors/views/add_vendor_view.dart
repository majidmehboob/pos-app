import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:uuid/uuid.dart';
import '../../../../database/app_database.dart';
import '../services/vendor_service.dart';
import '../../../../widgets/pos_button.dart';
import '../../../../widgets/pos_text_field.dart';

class AddVendorView extends ConsumerStatefulWidget {
  const AddVendorView({super.key});

  @override
  ConsumerState<AddVendorView> createState() => _AddVendorViewState();
}

class _AddVendorViewState extends ConsumerState<AddVendorView> {
  final _nameController = TextEditingController();
  final _contactPersonController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _contactPersonController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _saveVendor() async {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill required fields')),
      );
      return;
    }

    final repository = ref.read(vendorRepositoryProvider);
    final id = const Uuid().v4();

    await repository.addVendor(VendorsCompanion(
      id: Value(id),
      name: Value(_nameController.text),
      contactPerson: Value(_contactPersonController.text.isEmpty ? null : _contactPersonController.text),
      phone: Value(_phoneController.text.isEmpty ? null : _phoneController.text),
    ));

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Vendor')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            PosTextField(
              label: 'Vendor Name *',
              controller: _nameController,
              hint: 'Enter vendor name',
            ),
            const SizedBox(height: 16),
            PosTextField(
              label: 'Contact Person',
              controller: _contactPersonController,
              hint: 'Full name',
            ),
            const SizedBox(height: 16),
            PosTextField(
              label: 'Phone Number',
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              hint: '+123456789',
            ),
            const SizedBox(height: 32),
            PosButton(
              label: 'SAVE VENDOR',
              onPressed: _saveVendor,
            ),
          ],
        ),
      ),
    );
  }
}
