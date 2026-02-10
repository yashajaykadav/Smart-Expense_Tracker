import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_expense_tracker/core/database/expense_db.dart';
import 'package:smart_expense_tracker/core/widgets/budget_progress_bar.dart';
import 'package:smart_expense_tracker/core/widgets/category_budget_bar.dart';
import 'package:smart_expense_tracker/features/expense/add_expense_screen.dart';
import 'package:smart_expense_tracker/models/expense_model.dart';

class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  List<Expense> expenses = [];
  Map<String, double> categorySpent = {};
  Map<String, double> categoryBudgets = {};
  double monthlyBudget = 0;
  double monthlyTotal = 0;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  Future<void> _refreshData() async {
    final prefs = await SharedPreferences.getInstance();
    final allExpenses = await ExpenseDatabase.instance.getAllExpenses();
    final catTotals = await ExpenseDatabase.instance.getCategoryWiseTotal();
    final total = await ExpenseDatabase.instance.getCurrentMonthTotal();
    final budget = prefs.getDouble('monthly_budget') ?? 0;

    // Load individual category budgets
    Map<String, double> budgets = {};
    for (String cat in catTotals.keys) {
      budgets[cat] = prefs.getDouble('cat_budget_$cat') ?? 0.0;
    }

    if (!mounted) return;
    setState(() {
      expenses = allExpenses;
      categorySpent = catTotals;
      categoryBudgets = budgets;
      monthlyTotal = total;
      monthlyBudget = budget;
    });
  }

  Future<void> _setCategoryBudget(String category) async {
    final controller = TextEditingController();
    final current = categoryBudgets[category] ?? 0;
    if (current > 0) controller.text = current.toStringAsFixed(0);

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Set Limit: $category'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            prefixText: '₹ ',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final val = double.tryParse(controller.text);
              if (val != null) {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setDouble('cat_budget_$category', val);
                if (mounted) Navigator.pop(ctx);
                _refreshData();
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.grey.shade100,
        appBar: AppBar(
          title: const Text("Dashboard"),
          elevation: 0,
          bottom: const TabBar(
            tabs: [
              Tab(text: "Transactions"),
              Tab(text: "Budgets"),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
            );
            _refreshData();
          },
          label: const Text("Add Expense"),
          icon: const Icon(Icons.add),
        ),
        body: Column(
          children: [
            // Top Summary Card
            _buildSummaryCard(),

            // Tab View
            Expanded(
              child: TabBarView(
                children: [_buildTransactionList(), _buildCategoryList()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Total Spent",
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "₹${monthlyTotal.toStringAsFixed(0)}",
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "Monthly Limit",
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "₹${monthlyBudget.toStringAsFixed(0)}",
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.blueGrey,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          BudgetProgressBar(
            spent: monthlyTotal,
            budget: monthlyBudget > 0 ? monthlyBudget : 1,
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionList() {
    if (expenses.isEmpty) {
      return const Center(
        child: Text(
          "No expenses this month",
          style: TextStyle(color: Colors.grey),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: expenses.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final e = expenses[index];
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.blue.shade50,
              child: const Icon(Icons.receipt_long, color: Colors.blue),
            ),
            title: Text(
              e.category,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(e.note.isEmpty ? 'No details' : e.note),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  "-₹${e.amount}",
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                // Optional: Date could go here
              ],
            ),
            onLongPress: () async {
              await ExpenseDatabase.instance.deleteExpense(e.id!);
              _refreshData();
            },
          ),
        );
      },
    );
  }

  Widget _buildCategoryList() {
    if (categorySpent.isEmpty) {
      return const Center(
        child: Text(
          "No category data yet",
          style: TextStyle(color: Colors.grey),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 10, left: 4),
          child: Text(
            "Tap a category to set its limit",
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ),
        ...categorySpent.entries.map((entry) {
          return GestureDetector(
            onTap: () => _setCategoryBudget(entry.key),
            child: CategoryBudgetBar(
              category: entry.key,
              spent: entry.value,
              budget: categoryBudgets[entry.key] ?? 0.0,
            ),
          );
        }),
      ],
    );
  }
}
