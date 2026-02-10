import 'package:flutter/material.dart';
import 'package:smart_expense_tracker/core/database/expense_db.dart';
import 'package:smart_expense_tracker/services/insight_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class InsightScreen extends StatefulWidget {
  const InsightScreen({super.key});

  @override
  State<InsightScreen> createState() => _InsightScreenState();
}

class _InsightScreenState extends State<InsightScreen> {
  final InsightService _insightService = InsightService();
  List<Map<String, dynamic>> insights = [];
  Map<String, double> categoryTotals = {};
  bool isLoading = true;
  double? monthlyBudget;

  @override
  void initState() {
    super.initState();
    _loadMonthlyBudget();
    loadCategoryData();
  }

  Future<void> _loadMonthlyBudget() async {
    final prefs = await SharedPreferences.getInstance();
    final budget = prefs.getDouble('monthly_budget');

    setState(() {
      monthlyBudget = budget;
    });

    await _loadInsights();
  }

  Future<void> loadCategoryData() async {
    final data = await ExpenseDatabase.instance.getCategoryWiseTotal();

    setState(() {
      categoryTotals = data;
    });
  }

  Future<void> _loadInsights() async {
    setState(() => isLoading = true);

    final data = await _insightService.getAllInsights(
      monthlyBudget: monthlyBudget,
    );

    setState(() {
      insights = data;
      isLoading = false;
    });
  }

  Widget _buildInsightCard(Map<String, dynamic> insight) {
    final type = insight['type'] as String? ?? 'insight';
    final color = Color(insight['color'] as int);

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: type == 'critical'
            ? BorderSide(color: Colors.red.shade300, width: 2)
            : type == 'warning'
            ? BorderSide(color: Colors.orange.shade300, width: 1.5)
            : BorderSide.none,
      ),
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      color: type == 'critical' ? Colors.red.shade50 : null,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    insight['icon'] as String,
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    insight['title'] as String,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: type == 'critical'
                          ? Colors.red.shade800
                          : Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              insight['insight'] as String,
              style: TextStyle(
                fontSize: 14,
                color: type == 'critical'
                    ? Colors.red.shade800
                    : Colors.grey.shade800,
                height: 1.4,
              ),
            ),
            if (type == 'critical' || type == 'warning') ...[
              const SizedBox(height: 12),
              Divider(color: Colors.grey.shade300, height: 1),
              const SizedBox(height: 8),
              Text(
                type == 'critical'
                    ? '💡 Tip: Review your recent expenses and pause non-essential spending'
                    : '💡 Tip: Monitor daily spending and avoid impulse purchases',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.analytics_outlined, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 20),
          const Text(
            'No insights yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Add some expenses to get personalized insights',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _loadInsights,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Spending Insights'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 4,
        actions: [
          IconButton(
            onPressed: _loadInsights,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Insights',
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Analyzing your spending patterns...',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            )
          : insights.isEmpty
          ? _buildEmptyState()
          : RefreshIndicator(
              onRefresh: _loadInsights,
              child: ListView(
                children: [
                  const SizedBox(height: 16),
                  // Header Section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Smart Insights',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple.shade800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Based on your spending patterns',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Stats Summary Card
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 8.0,
                    ),
                    child: Card(
                      color: Colors.deepPurple.shade50,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            Icon(
                              Icons.auto_awesome,
                              color: Colors.deepPurple.shade600,
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                '${insights.length} personalized insights generated',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.deepPurple.shade800,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Insights List
                  const SizedBox(height: 8),
                  ...insights.map(_buildInsightCard),
                ],
              ),
            ),
      // Floating Action Button for manual refresh
      floatingActionButton: FloatingActionButton(
        onPressed: _loadInsights,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        tooltip: 'Generate Insights',
        child: const Icon(Icons.auto_awesome),
      ),
    );
  }
}
