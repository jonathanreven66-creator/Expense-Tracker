import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/transaction_model.dart';

class AddTransactionPage extends StatefulWidget {
  const AddTransactionPage({super.key, this.transaction});
  final TransactionModel? transaction;

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  String _type = 'expense';
  String _category = 'Food';
  DateTime _date = DateTime.now();
  bool _saving = false;

  static const _expenseCategories = ['Food', 'Transport', 'Shopping', 'Bills', 'Health', 'Entertainment', 'Education', 'Other'];
  static const _incomeCategories = ['Salary', 'Business', 'Investment', 'Gift', 'Other'];

  @override
  void initState() {
    super.initState();
    final item = widget.transaction;
    if (item != null) {
      _title.text = item.title;
      _amount.text = item.amount.toStringAsFixed(item.amount.truncateToDouble() == item.amount ? 0 : 2);
      _note.text = item.note ?? '';
      _type = item.type;
      _category = item.category;
      _date = item.date;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final transaction = TransactionModel(
      id: widget.transaction?.id,
      title: _title.text.trim(),
      amount: double.parse(_amount.text.trim().replaceAll(',', '.')),
      type: _type,
      category: _category,
      date: _date,
      note: _note.text.trim().isEmpty ? null : _note.text.trim(),
    );
    try {
      if (transaction.id == null) {
        await DatabaseHelper.instance.insertTransaction(transaction.toMap()..remove('id'));
      } else {
        await DatabaseHelper.instance.updateTransaction(transaction.id!, transaction.toMap()..remove('id'));
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to save transaction: $e')));
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = _type == 'expense' ? _expenseCategories : _incomeCategories;
    if (!categories.contains(_category)) _category = categories.first;
    return Scaffold(
      appBar: AppBar(title: Text(widget.transaction == null ? 'Add transaction' : 'Edit transaction')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'expense', label: Text('Expense'), icon: Icon(Icons.arrow_upward)),
                ButtonSegment(value: 'income', label: Text('Income'), icon: Icon(Icons.arrow_downward)),
              ],
              selected: {_type},
              onSelectionChanged: (value) => setState(() {
                _type = value.first;
                _category = _type == 'expense' ? _expenseCategories.first : _incomeCategories.first;
              }),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Title', prefixIcon: Icon(Icons.edit_outlined), border: OutlineInputBorder()),
              validator: (v) => v == null || v.trim().isEmpty ? 'Enter a transaction title' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Amount (Rp)', prefixText: 'Rp ', border: OutlineInputBorder()),
              validator: (v) {
                final amount = double.tryParse((v ?? '').trim().replaceAll(',', '.'));
                return amount == null || amount <= 0 ? 'Enter an amount greater than zero' : null;
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
              items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) { if (v != null) setState(() => _category = v); },
            ),
            const SizedBox(height: 14),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_month_outlined),
              title: const Text('Date'),
              subtitle: Text(DateFormat('dd MMMM yyyy', 'id_ID').format(_date)),
              trailing: const Icon(Icons.chevron_right),
              onTap: _pickDate,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _note,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Note (optional)', border: OutlineInputBorder(), alignLabelWithHint: true),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
              child: _saving ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Text(widget.transaction == null ? 'Save transaction' : 'Save changes'),
            ),
          ],
        ),
      ),
    );
  }
}
