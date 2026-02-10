import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SetBudgetScreen extends StatefulWidget {
  const SetBudgetScreen({super.key});

  @override
  State<SetBudgetScreen> createState() => _SetBudgetScreenState();
}

class _SetBudgetScreenState extends State<SetBudgetScreen> {
  final TextEditingController _budgetController = TextEditingController();

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Set Monthly Budget')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _budgetController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Enter budget amount',
              ),
            ),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () async {
                if (_budgetController.text.isEmpty) return;

                final budget =
                    double.tryParse(_budgetController.text);

                if (budget == null || budget <= 0) return;

                final prefs = await SharedPreferences.getInstance();
                await prefs.setDouble('monthly_budget', budget);

                Navigator.pop(context);
              },
              child: const Text('Save Budget'),
            ),
          ],
        ),
      ),
    );
  }
}
