import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_expense_tracker/core/database/expense_db.dart';
import 'package:smart_expense_tracker/widgets/liquid_budget_widget.dart';
import 'package:smart_expense_tracker/features/expense/add_expense_screen.dart';
import 'package:smart_expense_tracker/features/insights/insight_screen.dart';
import 'package:smart_expense_tracker/features/charts/category_chart_screen.dart';

class BudgetDashboard extends StatefulWidget {
  const BudgetDashboard({super.key});

  @override
  State<BudgetDashboard> createState() => _BudgetDashboardState();
}

class _BudgetDashboardState extends State<BudgetDashboard> 
    with SingleTickerProviderStateMixin {
  
  double? monthlyBudget;
  double monthlyTotal = 0;
  double dailyAverage = 0;
  double projectedMonthly = 0;
  Map<String, double> categoryData = {};
  
  late AnimationController _refreshController;
  
  @override
  void initState() {
    super.initState();
    _refreshController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    loadData();
  }
  
  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }
  
  Future<void> loadData() async {
    final pref = await SharedPreferences.getInstance();
    final budget = pref.getDouble('monthly_budget');
    final total = await ExpenseDatabase.instance.getCurrentMonthTotal();
    final data = await ExpenseDatabase.instance.getCurrentMonthCategoryWiseExpenses();
    
    // Calculate daily average
    final now = DateTime.now();
    final daysPassed = now.day;
    final dailyAvg = daysPassed > 0 ? total / daysPassed : 0;
    final double projected = dailyAvg * 30;
    
    setState(() {
      monthlyBudget = budget;
      monthlyTotal = total;
      dailyAverage = dailyAverage;
      projectedMonthly = projected;
      categoryData = data;
    });
    
    _refreshController.forward(from: 0.0);
  }
  
  Future<void> _setBudget() async {
    final TextEditingController controller = TextEditingController();
    
    final result = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set Monthly Budget'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            hintText: 'Enter amount',
            prefixText: '₹',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final value = double.tryParse(controller.text);
              if (value != null && value > 0) {
                Navigator.pop(context, value);
              }
            },
            child: const Text('Set'),
          ),
        ],
      ),
    );
    
    if (result != null) {
      final pref = await SharedPreferences.getInstance();
      await pref.setDouble('monthly_budget', result);
      await loadData();
    }
  }
  
  Widget _buildStatsCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildCategoryList() {
    if (categoryData.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Center(
            child: Text('No expenses this month'),
          ),
        ),
      );
    }
    
    final sortedEntries = categoryData.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Top Categories',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...sortedEntries.take(3).map((entry) {
              final percentage = monthlyBudget != null && monthlyBudget! > 0
                  ? (entry.value / monthlyBudget! * 100)
                  : 0;
              
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.key,
                            style: const TextStyle(fontSize: 14),
                          ),
                          const SizedBox(height: 4),
                          LinearProgressIndicator(
                            value: percentage / 100,
                            backgroundColor: Colors.grey.shade200,
                            color: percentage > 80 
                                ? Colors.red 
                                : percentage > 50 
                                  ? Colors.orange 
                                  : Colors.green,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '₹${entry.value.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Budget Dashboard'),
        centerTitle: true,
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
        elevation: 4,
        actions: [
          IconButton(
            onPressed: loadData,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Liquid Budget Widget
                Center(
                  child: LiquidBudgetWidget(
                    currentSpent: monthlyTotal,
                    totalBudget: monthlyBudget ?? 1000,
                    width: 120,
                    height: 240,
                    onTap: monthlyBudget == null ? _setBudget : null,
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Set Budget Button
                if (monthlyBudget == null)
                  ElevatedButton.icon(
                    onPressed: _setBudget,
                    icon: const Icon(Icons.account_balance_wallet),
                    label: const Text('Set Monthly Budget'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _setBudget,
                          child: const Text('Edit Budget'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AddExpenseScreen(),
                              ),
                            ).then((_) => loadData());
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Add Expense'),
                        ),
                      ),
                    ],
                  ),
                
                const SizedBox(height: 24),
                
                // Stats Grid
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  childAspectRatio: 1.2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  children: [
                    _buildStatsCard(
                      'Spent This Month',
                      '₹${monthlyTotal.toStringAsFixed(0)}',
                      Icons.account_balance_wallet,
                      Colors.blue,
                    ),
                    _buildStatsCard(
                      'Daily Average',
                      '₹${dailyAverage.toStringAsFixed(0)}',
                      Icons.today,
                      Colors.green,
                    ),
                    _buildStatsCard(
                      'Projected Monthly',
                      '₹${projectedMonthly.toStringAsFixed(0)}',
                      Icons.trending_up,
                      Colors.orange,
                    ),
                    _buildStatsCard(
                      'Remaining',
                      monthlyBudget != null 
                          ? '₹${(monthlyBudget! - monthlyTotal).toStringAsFixed(0)}'
                          : 'Set Budget',
                      Icons.savings,
                      Colors.purple,
                    ),
                  ],
                ),
                
                const SizedBox(height: 24),
                
                // Quick Actions
                Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        const Text(
                          'Quick Actions',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildQuickAction(
                              icon: Icons.pie_chart,
                              label: 'Charts',
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const CategoryChartScreen(),
                                ),
                              ),
                            ),
                            _buildQuickAction(
                              icon: Icons.auto_awesome,
                              label: 'Insights',
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const InsightScreen(),
                                ),
                              ),
                            ),
                            _buildQuickAction(
                              icon: Icons.history,
                              label: 'History',
                              onTap: () {
                                // Navigate to expense list
                              },
                            ),
                            _buildQuickAction(
                              icon: Icons.settings,
                              label: 'Settings',
                              onTap: () {
                                // Navigate to settings
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Top Categories
                _buildCategoryList(),
                
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddExpenseScreen(),
            ),
          ).then((_) => loadData());
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Expense'),
        backgroundColor: Colors.blue.shade700,
      ),
    );
  }
  
  Widget _buildQuickAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        IconButton.filled(
          onPressed: onTap,
          icon: Icon(icon),
          style: IconButton.styleFrom(
            backgroundColor: Colors.blue.shade50,
            foregroundColor: Colors.blue.shade700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }
}