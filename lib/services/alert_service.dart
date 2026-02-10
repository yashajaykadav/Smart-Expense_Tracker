import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AlertService {
  static const String alert80Key = 'alert_80_shown';
  static const String alert100Key = 'alert_100_shown';
  static const String alertMonthKey = 'alert_month';
  
  final SharedPreferences _prefs;
  
  AlertService(this._prefs);
  
  // Factory method to create instance
  static Future<AlertService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return AlertService(prefs);
  }
  
  // Get current month string in format "2024-01"
  String _getCurrentMonthKey() {
    final now = DateTime.now();
    return "${now.year}-${now.month.toString().padLeft(2, '0')}";
  }
  
  // Reset alerts for new month
  Future<void> _resetAlertsIfNewMonth() async {
    final currentMonth = _getCurrentMonthKey();
    final savedMonth = _prefs.getString(alertMonthKey);
    
    if (savedMonth != currentMonth) {
      await _prefs.setBool(alert80Key, false);
      await _prefs.setBool(alert100Key, false);
      await _prefs.setString(alertMonthKey, currentMonth);
    }
  }
  
  // Check and get budget alerts
  Future<List<Map<String, dynamic>>> checkBudgetAlerts({
    required double total,
    required double? budget,
  }) async {
    if (budget == null || budget <= 0) {
      return []; // No budget set, no alerts
    }
    
    await _resetAlertsIfNewMonth();
    
    final List<Map<String, dynamic>> alerts = [];
    final alert80Shown = _prefs.getBool(alert80Key) ?? false;
    final alert100Shown = _prefs.getBool(alert100Key) ?? false;
    
    final percentage = total / budget;
    
    // 🟡 80% Warning Alert (Orange)
    if (percentage >= 0.8 && percentage < 1.0 && !alert80Shown) {
      alerts.add({
        'title': '⚠️ Budget Warning',
        'insight': 'You\'ve used ${(percentage * 100).toStringAsFixed(1)}% of your ₹${budget.toStringAsFixed(2)} budget. '
                   'Consider reducing non-essential expenses.',
        'icon': '⚠️',
        'color': Colors.orange.value,
        'priority': 1, // Higher number = higher priority
        'type': 'warning',
      });
      
      await _prefs.setBool(alert80Key, true);
    }
    
    // 🔴 100% Critical Alert (Red)
    if (percentage >= 1.0 && !alert100Shown) {
      final exceededBy = total - budget;
      alerts.add({
        'title': '🚨 Budget Exceeded',
        'insight': 'You exceeded your budget by ₹${exceededBy.toStringAsFixed(2)}! '
                   '(${(percentage * 100).toStringAsFixed(1)}% used). '
                   'Immediate expense control needed.',
        'icon': '🚨',
        'color': Colors.red.value,
        'priority': 2, // Highest priority
        'type': 'critical',
      });
      
      await _prefs.setBool(alert100Key, true);
    }
    
    // 🟢 50% Info Alert (Green)
    if (percentage >= 0.5 && percentage < 0.8) {
      alerts.add({
        'title': '✅ Budget on Track',
        'insight': 'You\'ve used ${(percentage * 100).toStringAsFixed(1)}% of your budget. '
                   'Good spending discipline so far!',
        'icon': '✅',
        'color': Colors.green.value,
        'priority': 0, // Low priority (info only)
        'type': 'info',
      });
    }
    
    return alerts;
  }
  
  // Reset alerts manually (for testing/debug)
  Future<void> resetAllAlerts() async {
    await _prefs.remove(alert80Key);
    await _prefs.remove(alert100Key);
    await _prefs.remove(alertMonthKey);
  }
  
  // Check if any alert has been shown this month
  Future<bool> hasShownAnyAlert() async {
    await _resetAlertsIfNewMonth();
    final alert80Shown = _prefs.getBool(alert80Key) ?? false;
    final alert100Shown = _prefs.getBool(alert100Key) ?? false;
    return alert80Shown || alert100Shown;
  }
  
  // Get current alert states
  Future<Map<String, dynamic>> getAlertStatus() async {
    await _resetAlertsIfNewMonth();
    return {
      'currentMonth': _getCurrentMonthKey(),
      'alert80Shown': _prefs.getBool(alert80Key) ?? false,
      'alert100Shown': _prefs.getBool(alert100Key) ?? false,
    };
  }
}