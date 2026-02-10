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
  void initState() {
    super.initState();
    _loadCurrentBudget();
  }

  // Load existing budget so the user can edit it
  Future<void> _loadCurrentBudget() async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getDouble('monthly_budget');
    if (current != null) {
      setState(() {
        _budgetController.text = current.toStringAsFixed(0);
      });
    }
  }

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
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Monthly Limit',
                prefixText: '₹ ',
                border: OutlineInputBorder(),
                hintText: 'e.g. 5000',
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _saveBudget,
                child: const Text('Save Budget'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveBudget() async {
    final text = _budgetController.text.trim();

    if (text.isEmpty) {
      _showError("Please enter an amount.");
      return;
    }

    final budget = double.tryParse(text);

    if (budget == null || budget <= 0) {
      _showError("Please enter a valid positive number.");
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('monthly_budget', budget);

    if (!mounted) return;

    // Reset alert flags when a new budget is set
    await prefs.setBool('alert_80_shown', false);
    await prefs.setBool('alert_100_shown', false);

    Navigator.pop(context);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }
}
