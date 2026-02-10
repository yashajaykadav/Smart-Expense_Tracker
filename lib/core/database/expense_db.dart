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
  final lastMonth = DateTime(now.year, now.month - 1, 1);
  final lastMonthStart = '${lastMonth.year}-${lastMonth.month.toString().padLeft(2, '0')}-01';
  final lastMonthEnd = '${lastMonth.year}-${lastMonth.month.toString().padLeft(2, '0')}-${DateTime(lastMonth.year, lastMonth.month + 1, 0).day.toString().padLeft(2, '0')}';
  
  final result = await db.rawQuery('''
    SELECT SUM(amount) as total 
    FROM expenses 
    WHERE date BETWEEN ? AND ?
  ''', [lastMonthStart, lastMonthEnd]);
  
  final total = result.first['total'] as double?;
  return total ?? 0.0;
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
}
