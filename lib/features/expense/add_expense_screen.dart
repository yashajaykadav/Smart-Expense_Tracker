import 'package:flutter/material.dart';
import '../../models/expense_model.dart';
import '../../core/database/expense_db.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  String category = 'Food';
  String paymentMode = 'UPI';

  final List<String> categories = [
    'Food',
    'Travel',
    'Rent',
    'Shopping',
    'Other',
  ];

  final List<String> paymentModes = ['UPI', 'Cash', 'Card'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Expenses")),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Amount'),
            ),
            const SizedBox(height: 10),

            DropdownButtonFormField(
              initialValue: category,
              items: categories.map((c) {
                return DropdownMenuItem(value: c, child: Text(c));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  category = value!;
                });
              },
              decoration: const InputDecoration(labelText: 'Category'),
            ),
            const SizedBox(height: 10),

            DropdownButtonFormField(
              initialValue: paymentMode,
              items: paymentModes.map((p) {
                return DropdownMenuItem(value: p, child: Text(p));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  paymentMode = value!;
                });
                
              },
              decoration: const InputDecoration(labelText: 'Payment Mode'),

            ),
              const SizedBox(height: 10),

              TextField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: 'Note'
                ),
              ),

              const SizedBox(height: 10),

              ElevatedButton(onPressed: ()async {
                if(_amountController.text.isEmpty)return;

                final expense = Expense(amount: double.parse(_amountController.text), category: category, note:_noteController.text, date: DateTime.now().toString().substring(0,10), paymentMode: paymentMode,);

                await ExpenseDatabase.instance.insertExpense(expense);
                Navigator.pop(context);
              }, child: const Text('Save Text'),)
          ],
        ),
      ),
    );
  }
}
