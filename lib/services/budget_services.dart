import 'package:shared_preferences/shared_preferences.dart';

class BudgetService {
  static const _budgetKey = 'monthly_budget';

  Future<void> saveBudget(double amount) async {
    final pref = await SharedPreferences.getInstance();
    await pref.setDouble(_budgetKey, amount);
  }

  Future<double?> getbudget() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_budgetKey);
  }
}
