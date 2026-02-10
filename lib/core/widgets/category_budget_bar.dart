import 'package:flutter/material.dart';

class CategoryBudgetBar extends StatelessWidget {
  final String category;
  final double spent;
  final double budget;

  const CategoryBudgetBar({
    super.key,
    required this.category,
    required this.spent,
    required this.budget,
  });

  @override
  Widget build(BuildContext context) {
    // Safety check: Avoid division by zero
    final double percent = budget > 0 ? (spent / budget) : 0.0;
    
    // Clamp for color logic (allow up to 1.5x for color calculation)
    final double displayPercent = percent.clamp(0.0, 1.5);

    Color color;
    if (displayPercent >= 1) {
      color = Colors.red;
    } else if (displayPercent >= 0.8) {
      color = Colors.orange;
    } else {
      color = Colors.green;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                category,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              Text(
                "${(percent * 100).toStringAsFixed(0)}%",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              // Ensure value is strictly between 0.0 and 1.0 for the widget
              value: percent > 1.0 ? 1.0 : percent,
              minHeight: 10,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "₹${spent.toStringAsFixed(0)} / ₹${budget.toStringAsFixed(0)}",
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }
}