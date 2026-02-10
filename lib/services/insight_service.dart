import 'package:smart_expense_tracker/core/database/expense_db.dart';

class InsightService {
  final ExpenseDatabase _db = ExpenseDatabase.instance;

  // Insight 1: Top Category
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

  // Insight 2: Month-over-Month Comparison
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

  // Insight 3: Payment Mode Habit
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

  // Insight 4: Spending Pattern (Time-based)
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

  // Insight 5: Category Distribution Insight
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

  // Helper method for daily average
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

  // Get all insights at once
  Future<List<Map<String, dynamic>>> getAllInsights() async {
    return [
      {
        'title': 'Top Spending Category',
        'insight': await getTopCategoryInsight(),
        'icon': '📊',
        'color': 0xFF4CAF50, // Green
      },
      {
        'title': 'Monthly Comparison',
        'insight': await getMonthOverMonthInsight(),
        'icon': '📈',
        'color': 0xFF2196F3, // Blue
      },
      {
        'title': 'Payment Habit',
        'insight': await getPaymentModeInsight(),
        'icon': '💳',
        'color': 0xFF9C27B0, // Purple
      },
      {
        'title': 'Spending Pattern',
        'insight': await getSpendingPatternInsight(),
        'icon': '⏰',
        'color': 0xFFFF9800, // Orange
      },
      {
        'title': 'Category Focus',
        'insight': await getCategoryDistributionInsight(),
        'icon': '🎯',
        'color': 0xFFF44336, // Red
      },
    ];
  }
}