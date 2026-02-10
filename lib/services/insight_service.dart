import 'package:smart_expense_tracker/core/database/expense_db.dart';
import 'package:smart_expense_tracker/services/alert_service.dart';

class InsightService {
  final ExpenseDatabase _db = ExpenseDatabase.instance;
  late final AlertService _alertService;

  InsightService() {
    _initializeAlertService();
  }

  Future<void> _initializeAlertService() async {
    _alertService = await AlertService.create();
  }

  Future<List<Map<String, dynamic>>> getAllInsights({
    double? monthlyBudget,
  }) async {
    final List<Map<String, dynamic>> insights = [];

    final spendingInsights = await _getSpendingInsights();
    insights.addAll(spendingInsights);

    if (monthlyBudget != null && monthlyBudget > 0) {
      final monthlyTotal = await _db.getCurrentMonthTotal();
      final budgetAlerts = await _alertService.checkBudgetAlerts(
        total: monthlyTotal,
        budget: monthlyBudget,
      );

      insights.insertAll(0, budgetAlerts);
    }

    insights.sort((a, b) {
      final priorityA = a['priority'] as int? ?? 0;
      final priorityB = b['priority'] as int? ?? 0;
      return priorityB.compareTo(priorityA);
    });

    return insights;
  }

  Future<List<Map<String, dynamic>>> _getSpendingInsights() async {
    return [
      {
        'title': 'Top Spending Category',
        'insight': await getTopCategoryInsight(),
        'icon': '📊',
        'color': 0xFF4CAF50,
        'priority': 0,
        'type': 'insight',
      },
      {
        'title': 'Monthly Comparison',
        'insight': await getMonthOverMonthInsight(),
        'icon': '📈',
        'color': 0xFF2196F3,
        'priority': 0,
        'type': 'insight',
      },
      {
        'title': 'Payment Habit',
        'insight': await getPaymentModeInsight(),
        'icon': '💳',
        'color': 0xFF9C27B0,
        'priority': 0,
        'type': 'insight',
      },
      {
        'title': 'Spending Pattern',
        'insight': await getSpendingPatternInsight(),
        'icon': '⏰',
        'color': 0xFFFF9800,
        'priority': 0,
        'type': 'insight',
      },
      {
        'title': 'Category Focus',
        'insight': await getCategoryDistributionInsight(),
        'icon': '🎯',
        'color': 0xFFF44336,
        'priority': 0,
        'type': 'insight',
      },
    ];
  }

  Future<String> getTopCategoryInsight() async {
    final categoryData = await _db.getCurrentMonthCategoryWiseExpenses();
    
    if (categoryData.isEmpty) {
      return 'No spending recorded yet. Add some expenses to get insights!';
    }
    
    final sorted = categoryData.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    final topCategory = sorted.first.key;
    final topAmount = sorted.first.value;
    
    return 'You spent most on **$topCategory** this month (₹${topAmount.toStringAsFixed(2)}).';
  }
  
  Future<String> getMonthOverMonthInsight() async {
    final currentTotal = await _db.getCurrentMonthTotal();
    final lastTotal = await _db.getLastMonthTotal();
    
    if (currentTotal == 0 && lastTotal == 0) {
      return 'No spending recorded in the last two months.';
    }
    
    if (lastTotal == 0) {
      return 'This is your first month tracking expenses! Current total: ₹${currentTotal.toStringAsFixed(2)}';
    }
    
    final growth = ((currentTotal - lastTotal) / lastTotal * 100);
    
    if (growth > 0) {
      return 'Your spending **increased by ${growth.abs().toStringAsFixed(1)}%** compared to last month.';
    } else if (growth < 0) {
      return 'Great! You **saved ${growth.abs().toStringAsFixed(1)}%** compared to last month.';
    } else {
      return 'Your spending is exactly the same as last month.';
    }
  }
  
  Future<String> getPaymentModeInsight() async {
    final paymentData = await _db.getCurrentMonthPaymentModeTotals();
    
    if (paymentData.isEmpty) {
      return 'No payment methods recorded yet.';
    }
    
    final sorted = paymentData.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    final topMethod = sorted.first.key;
    final topAmount = sorted.first.value;
    final total = await _db.getCurrentMonthTotal();
    final percentage = total > 0 ? (topAmount / total * 100) : 0;
    
    return '**$topMethod** is your most used payment method (${percentage.toStringAsFixed(1)}% of expenses).';
  }
  
  Future<String> getSpendingPatternInsight() async {
    final currentTotal = await _db.getCurrentMonthTotal();
    final dailyAverage = await _getDailyAverage();
    
    if (currentTotal == 0) return 'No spending this month.';
    
    final now = DateTime.now();
    final daysPassed = now.day;
    final projectedMonthly = dailyAverage * 30;
    
    if (dailyAverage > 0) {
      return 'You spend **₹${dailyAverage.toStringAsFixed(2)} daily** on average. Projected monthly total: ₹${projectedMonthly.toStringAsFixed(2)}';
    }
    
    return 'Track your daily spending to see patterns.';
  }
  
  Future<String> getCategoryDistributionInsight() async {
    final categoryData = await _db.getCurrentMonthCategoryWiseExpenses();
    
    if (categoryData.length < 2) {
      return categoryData.isEmpty 
          ? 'Add expenses in different categories to see distribution.'
          : 'All your spending is in ${categoryData.keys.first}. Try diversifying!';
    }
    
    final sorted = categoryData.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    final topCategory = sorted.first.key;
    final secondCategory = sorted.length > 1 ? sorted[1].key : '';
    
    return 'Your top two spending categories are **$topCategory** and **$secondCategory**.';
  }
  
  Future<double> _getDailyAverage() async {
    final db = await _db.database;
    final now = DateTime.now();
    final monthPattern = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    
    final result = await db.rawQuery('''
      SELECT COUNT(DISTINCT date) as days, SUM(amount) as total
      FROM expenses
      WHERE date LIKE ?
    ''', ['$monthPattern%']);
    
    final days = (result.first['days'] as int?) ?? 0;
    final total = (result.first['total'] as num?)?.toDouble() ?? 0.0;
    
    return days > 0 ? total / days : 0.0;
  }
  
  // Get alert status
  Future<Map<String, dynamic>> getAlertStatus() async {
    return await _alertService.getAlertStatus();
  }

  // Reset alerts
  Future<void> resetAlerts() async {
    await _alertService.resetAllAlerts();
  }
}