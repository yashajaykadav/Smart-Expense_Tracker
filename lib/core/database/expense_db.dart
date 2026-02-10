import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../models/expense_model.dart';

class ExpenseDatabase {
  static final ExpenseDatabase instance = ExpenseDatabase._init();
  static Database? _database;

  ExpenseDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('expenses.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount REAL,
        category TEXT,
        note TEXT,
        date TEXT,
        paymentMode TEXT
      )
    ''');
    
    await db.execute('''
    CREATE TABLE expenses (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      amount REAL,
      category TEXT,
      note TEXT,
      date TEXT,
      paymentMode TEXT
    )
  ''');

    // NEW: Category budgets table
    await db.execute('''
    CREATE TABLE category_budgets (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      category TEXT UNIQUE,
      budget_amount REAL,
      created_at TEXT
    )
  ''');
  }

  Future<int> insertExpense(Expense expense) async {
    final db = await instance.database;

    return await db.insert('expenses', expense.toMap());
  }

  Future<List<Expense>> getAllExpenses() async {
    final db = await instance.database;
    final result = await db.query('expenses', orderBy: 'date DESC');

    return result.map((e) => Expense.fromMap(e)).toList();
  }

  Future<void> deleteExpense(int id) async {
    final db = await instance.database;

    await db.delete('expenses', where: 'id=?', whereArgs: [id]);
  }

  Future<double> getCurrentMonthTotal() async {
    final db = await instance.database;

    final now = DateTime.now();
    final currentMonth = now.month.toString().padLeft(2, '0');
    final currentYear = now.year.toString();

    final monthPattern = '$currentYear-$currentMonth';

    final result = await db.rawQuery(
      '''
      SELECT SUM(amount)as total 
      FROM expenses
      WHERE date LIKE ? 

      ''',
      ['$monthPattern-%'],
    );

    final total = result.first['total'] as double?;
    return total ?? 0.0;
  }

  Future<Map<String, double>> getCategoryWiseExpense() async {
    final db = await instance.database;

    final result = await db.rawQuery('''SELECT category,sum(amount) as total 
    FROM expenses 
    GROUP BY category''');

    Map<String, double> data = {};
    for (var row in result) {
      data[row['category'] as String] = (row['total'] as num).toDouble();
    }
    return data;
  }

Future<double> getLastMonthTotal() async {
  final db = await instance.database;

  final now = DateTime.now();
    final lastMonth = DateTime(now.year, now.month - 1);

    final start =
        '${lastMonth.year}-${lastMonth.month.toString().padLeft(2, '0')}-01';
    final end = '${now.year}-${now.month.toString().padLeft(2, '0')}-01';

  final result = await db.rawQuery('''
    SELECT SUM(amount) as total FROM expenses
    WHERE date >= ? AND date < ?
  ''',
      [start, end],
    );

    return result.first['total'] == null
        ? 0.0
        : (result.first['total'] as num).toDouble();
}

Future<Map<String, double>> getPaymentModeWiseTotals() async {
  final db = await instance.database;
  
  final result = await db.rawQuery('''
    SELECT paymentMode, SUM(amount) as total
    FROM expenses
    GROUP BY paymentMode
    ORDER BY total DESC
  ''');
  
  Map<String, double> data = {};
  for (var row in result) {
    data[row['paymentMode'] as String] = (row['total'] as num).toDouble();
  }
  return data;
}
Future<Map<String, double>> getCurrentMonthPaymentModeTotals() async {
  final db = await instance.database;
  
  final now = DateTime.now();
  final monthPattern = '${now.year}-${now.month.toString().padLeft(2, '0')}';
  
  final result = await db.rawQuery('''
    SELECT paymentMode, SUM(amount) as total
    FROM expenses
    WHERE date LIKE ?
    GROUP BY paymentMode
    ORDER BY total DESC
  ''', ['$monthPattern%']);
  
  Map<String, double> data = {};
  for (var row in result) {
    data[row['paymentMode'] as String] = (row['total'] as num).toDouble();
  }
  return data;
}
Future<double> getMonthOverMonthGrowth() async {
  final currentTotal = await getCurrentMonthTotal();
  final lastTotal = await getLastMonthTotal();
  
  if (lastTotal == 0) return currentTotal > 0 ? 100.0 : 0.0;
  
  return ((currentTotal - lastTotal) / lastTotal * 100);
}

Future<Map<String, double>> getCategoryWiseTotal() async {
    final db = await database;

    final result = await db.rawQuery('''
    SELECT category, SUM(amount) as total
    FROM expenses
    WHERE strftime('%Y-%m', date) = strftime('%Y-%m', 'now')
    GROUP BY category
  ''');

    Map<String, double> data = {};

    for (var row in result) {
      data[row['category'] as String] = (row['total'] as num).toDouble();
    }

    return data;
  }

  // Category budget methods
  Future<void> setCategoryBudget(String category, double budget) async {
    final db = await instance.database;

    await db.insert('category_budgets', {
      'category': category,
      'budget_amount': budget,
      'created_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<double?> getCategoryBudget(String category) async {
    final db = await instance.database;

    final result = await db.query(
      'category_budgets',
      where: 'category = ?',
      whereArgs: [category],
    );

    if (result.isNotEmpty) {
      return result.first['budget_amount'] as double?;
    }
    return null;
  }

  Future<Map<String, double>> getAllCategoryBudgets() async {
    final db = await instance.database;

    final result = await db.query('category_budgets');

    Map<String, double> budgets = {};
    for (var row in result) {
      budgets[row['category'] as String] = (row['budget_amount'] as num)
          .toDouble();
    }
    return budgets;
  }

  // Get category totals for current month
  Future<Map<String, double>> getCurrentMonthCategoryTotals() async {
    final db = await instance.database;

    final now = DateTime.now();
    final monthPattern = '${now.year}-${now.month.toString().padLeft(2, '0')}';

    final result = await db.rawQuery(
      '''
    SELECT category, SUM(amount) as total
    FROM expenses
    WHERE date LIKE ?
    GROUP BY category
  ''',
      ['$monthPattern%'],
    );

    Map<String, double> totals = {};
    for (var row in result) {
      totals[row['category'] as String] = (row['total'] as num).toDouble();
    }
    return totals;
  }

  Future<Map<String, double>> getCurrentMonthCategoryWiseExpenses() async {
    final db = await instance.database;

    final now = DateTime.now();
    final monthPattern = '${now.year}-${now.month.toString().padLeft(2, '0')}';

    final result = await db.rawQuery(
      '''
    SELECT category, SUM(amount) as total
    FROM expenses
    WHERE date LIKE ?
    GROUP BY category
    ORDER BY total DESC
  ''',
      ['$monthPattern%'],
    );

    Map<String, double> data = {};
    for (var row in result) {
      data[row['category'] as String] = (row['total'] as num).toDouble();
    }
    return data;
  }
}
