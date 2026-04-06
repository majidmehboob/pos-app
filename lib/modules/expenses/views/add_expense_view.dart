import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:uuid/uuid.dart';
import '../../../../database/app_database.dart';
import '../services/expense_service.dart';
import '../../../../widgets/pos_button.dart';
import '../../../../widgets/pos_text_field.dart';

class AddExpenseView extends ConsumerStatefulWidget {
  const AddExpenseView({super.key});

  @override
  ConsumerState<AddExpenseView> createState() => _AddExpenseViewState();
}

class _AddExpenseViewState extends ConsumerState<AddExpenseView> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _categoryController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  void _saveExpense() async {
    if (_titleController.text.isEmpty || _amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill required fields')),
      );
      return;
    }

    final repository = ref.read(expenseRepositoryProvider);
    final id = const Uuid().v4();

    await repository.addExpense(ExpensesCompanion(
      id: Value(id),
      title: Value(_titleController.text),
      amount: Value(double.parse(_amountController.text)),
      category: Value(_categoryController.text.isEmpty ? 'General' : _categoryController.text),
      date: Value(DateTime.now()),
    ));

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Expense')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            PosTextField(
              label: 'Expense Title *',
              controller: _titleController,
              hint: 'e.g., Rent, Electricity Bill',
            ),
            const SizedBox(height: 16),
            PosTextField(
              label: 'Amount *',
              controller: _amountController,
              keyboardType: TextInputType.number,
              hint: '0.00',
            ),
            const SizedBox(height: 16),
            PosTextField(
              label: 'Category',
              controller: _categoryController,
              hint: 'Utilities, Salary, etc.',
            ),
            const SizedBox(height: 32),
            PosButton(
              label: 'SAVE EXPENSE',
              onPressed: _saveExpense,
            ),
          ],
        ),
      ),
    );
  }
}
