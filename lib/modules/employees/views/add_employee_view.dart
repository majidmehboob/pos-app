import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../settings/viewmodels/app_settings_viewmodel.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:uuid/uuid.dart';
import '../../../../database/app_database.dart';
import '../services/employee_service.dart';
import '../../../../widgets/pos_button.dart';
import '../../../../widgets/pos_text_field.dart';

class AddEmployeeView extends ConsumerStatefulWidget {
  final Employee? employee;
  const AddEmployeeView({super.key, this.employee});

  @override
  ConsumerState<AddEmployeeView> createState() => _AddEmployeeViewState();
}

class _AddEmployeeViewState extends ConsumerState<AddEmployeeView> {
  late final TextEditingController _nameController;
  late final TextEditingController _roleController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _pinController;
  bool _obscurePin = true;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.employee?.name);
    _roleController = TextEditingController(text: widget.employee?.role);
    _phoneController = TextEditingController(text: widget.employee?.phone);
    _emailController = TextEditingController(text: widget.employee?.email);
    _pinController = TextEditingController(text: widget.employee?.pin);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _roleController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  bool get _isEditing => widget.employee != null;

  void _saveEmployee() async {
    if (_nameController.text.isEmpty || _roleController.text.isEmpty || _pinController.text.length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill required fields (Name, Role, and 4-digit PIN)')),
      );
      return;
    }

    final repository = ref.read(employeeRepositoryProvider);
    
    if (_isEditing) {
      await repository.updateEmployee(EmployeesTableCompanion(
        id: Value(widget.employee!.id),
        name: Value(_nameController.text.trim()),
        role: Value(_roleController.text.trim()),
        phone: Value(_phoneController.text.isEmpty ? null : _phoneController.text.trim()),
        email: Value(_emailController.text.isEmpty ? null : _emailController.text.trim()),
        pin: Value(_pinController.text.trim()),
      ));
    } else {
      final id = const Uuid().v4();
      await repository.addEmployee(EmployeesTableCompanion(
        id: Value(id),
        name: Value(_nameController.text.trim()),
        role: Value(_roleController.text.trim()),
        phone: Value(_phoneController.text.isEmpty ? null : _phoneController.text.trim()),
        email: Value(_emailController.text.isEmpty ? null : _emailController.text.trim()),
        pin: Value(_pinController.text.trim()),
      ));
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing ? 'Employee updated successfully!' : 'Employee added successfully!'), 
          backgroundColor: Colors.green
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appSettings = ref.watch(appSettingsProvider);
    final isGlassy = appSettings.isGlassyEffectEnabled;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Employee' : 'Add Employee'),
        backgroundColor: isGlassy ? Colors.transparent : theme.colorScheme.surface,
        elevation: 0,
        flexibleSpace: isGlassy 
          ? ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(color: Colors.transparent),
              ),
            )
          : null,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            PosTextField(
              label: 'Full Name *',
              controller: _nameController,
              hint: 'Enter employee name',
            ),
            const SizedBox(height: 16),
            PosTextField(
              label: 'Role *',
              controller: _roleController,
              hint: 'Cashier, Manager, etc.',
            ),
            const SizedBox(height: 16),
            PosTextField(
              label: 'Login PIN *',
              controller: _pinController,
              hint: '4-digit PIN',
              keyboardType: TextInputType.number,
              obscureText: _obscurePin,
              maxLength: 4,
              suffixIcon: IconButton(
                icon: Icon(_obscurePin ? Icons.visibility : Icons.visibility_off, size: 18),
                onPressed: () => setState(() => _obscurePin = !_obscurePin),
              ),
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
              label: 'Email',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              hint: 'employee@store.com',
            ),
            const SizedBox(height: 32),
            PosButton(
              label: _isEditing ? 'UPDATE EMPLOYEE' : 'SAVE EMPLOYEE',
              onPressed: _saveEmployee,
            ),
          ],
        ),
      ),
    );
  }
}
