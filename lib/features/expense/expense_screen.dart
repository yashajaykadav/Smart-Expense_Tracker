import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_expense_tracker/core/database/expense_db.dart';
import 'package:smart_expense_tracker/features/expense/add_expense_screen.dart';
import 'package:smart_expense_tracker/models/expense_model.dart';

class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  List<Expense> expenses = [];
  double? monthlyBudget;
  double monthlyTotal = 0;
  bool _show80Alert = false;
  bool _show100Alter = false;

  @override
  void initState() {
    super.initState();
    loadExpenses();
  }

  Future<void> loadExpenses() async {
    final data = await ExpenseDatabase.instance.getAllExpenses();
    final pref = await SharedPreferences.getInstance();
    final budget = pref.getDouble(
      'monthly_budget',
    ); 
    final total = await ExpenseDatabase.instance.getCurrentMonthTotal();
    setState(() {
      expenses = data;
      monthlyBudget = budget;
      monthlyTotal = total;
    });

    if (monthlyBudget != null) {
      if (monthlyTotal >= monthlyBudget! && !_show100Alter) {
        _show100Alter = true;
        _show80Alert = true;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Budget exceeded!"),
            backgroundColor: Colors.red,
          ),
        );
      } else if (monthlyTotal >= monthlyBudget! * 0.8 && !_show80Alert) {
        _show80Alert = true;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content:Text('You have Exceeded 80% of Budget'),
          backgroundColor: Colors.orangeAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Expenses")),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
          );
          loadExpenses();
        },
        child: const Icon(Icons.add),
      ),

      body: Column(
        children: [
          if (monthlyBudget != null)
            Container(
              padding: const EdgeInsets.all(15),
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: monthlyTotal > monthlyBudget!
                    ? Colors.red.shade100
                    : monthlyTotal >= monthlyBudget! * 0.8
                    ? Colors.orange.shade100
                    : Colors.green.shade100,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Monthly Budget',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      Text(
                        '₹${monthlyBudget!.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Spent this month',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      Text(
                        '₹${monthlyTotal.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: monthlyTotal > monthlyBudget!
                              ? Colors.red
                              : monthlyTotal >= monthlyBudget! * 0.8
                              ? Colors.orange
                              : Colors.green,
                        ),
                      ),
                      Text(
                        '${(monthlyTotal / monthlyBudget! * 100).toStringAsFixed(1)}% of budget',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          Expanded(
            child: expenses.isEmpty
                ? const Center(child: Text("No Expenses Yet"))
                : ListView.builder(
                    itemCount: expenses.length,
                    itemBuilder: (context, index) {
                      final e = expenses[index];

                      return ListTile(
                        title: Text('₹${e.amount} - ${e.category}'),
                        subtitle: Text(e.note),
                        trailing: IconButton(
                          onPressed: () async {
                            await ExpenseDatabase.instance.deleteExpense(e.id!);
                            loadExpenses();
                          },
                          icon: const Icon(Icons.delete),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
