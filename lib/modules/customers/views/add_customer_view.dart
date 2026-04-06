import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:uuid/uuid.dart';
import '../../../../database/app_database.dart';
import '../services/customer_service.dart';
import '../../../../widgets/pos_button.dart';
import '../../../../widgets/pos_text_field.dart';

class AddCustomerView extends ConsumerStatefulWidget {
  const AddCustomerView({super.key});

  @override
  ConsumerState<AddCustomerView> createState() => _AddCustomerViewState();
}

class _AddCustomerViewState extends ConsumerState<AddCustomerView> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _saveCustomer() async {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill required fields')),
      );
      return;
    }

    final repository = ref.read(customerRepositoryProvider);
    final id = const Uuid().v4();

    await repository.addCustomer(CustomersCompanion(
      id: Value(id),
      name: Value(_nameController.text),
      phone: Value(_phoneController.text.isEmpty ? null : _phoneController.text),
      email: Value(_emailController.text.isEmpty ? null : _emailController.text),
    ));

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Customer')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            PosTextField(
              label: 'Customer Name *',
              controller: _nameController,
              hint: 'Enter customer name',
            ),
            const SizedBox(height: 16),
            PosTextField(
              label: 'Phone Number',
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              hint: '+123456789',
            ),
            const SizedBox(height: 16),
            PosTextField(
              label: 'Email Address',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              hint: 'customer@email.com',
            ),
            const SizedBox(height: 32),
            PosButton(
              label: 'SAVE CUSTOMER',
              onPressed: _saveCustomer,
            ),
          ],
        ),
      ),
    );
  }
}
