import 'package:flutter/material.dart';
import 'package:smart_expense_tracker/features/charts/category_chart_screen.dart';
import 'package:smart_expense_tracker/features/dashboard/budget_dashboard.dart';
import 'package:smart_expense_tracker/features/insights/insight_screen.dart';
import 'features/budget/set_budget_screen.dart';
import 'features/expense/expense_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Expense Tracker',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
      home: const MainHomeScreen(),
    );
  }
}

class MainHomeScreen extends StatelessWidget {
  const MainHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_balance_wallet_outlined),
            tooltip: 'Set Budget',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SetBudgetScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.pie_chart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CategoryChartScreen()),
              );
            },
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const InsightScreen()),
              );
            },
            icon: const Icon(Icons.auto_awesome),
            tooltip: 'Get Insights',
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BudgetDashboard()),
              );
              
            },
            icon: const Icon(Icons.star),
            tooltip: 'Budget',
          ),
        ],
      ),
      body: const ExpenseScreen(), // Displays your list of expenses
    );
  }
}
