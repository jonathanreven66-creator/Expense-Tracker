import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final instance = DatabaseHelper._();
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final root = await getDatabasesPath();
    _db = await openDatabase(
      join(root, 'expense_tracker.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE transactions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            amount REAL NOT NULL,
            type TEXT NOT NULL CHECK(type IN ('income', 'expense')),
            category TEXT NOT NULL,
            date TEXT NOT NULL,
            note TEXT
          )
        ''');
      },
    );
    return _db!;
  }

  Future<List<Map<String, Object?>>> getTransactions() async {
    final db = await database;
    return db.query('transactions', orderBy: 'date DESC');
  }

  Future<int> insertTransaction(Map<String, Object?> values) async {
    return (await database).insert('transactions', values);
  }

  Future<int> updateTransaction(int id, Map<String, Object?> values) async {
    return (await database).update('transactions', values, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteTransaction(int id) async {
    return (await database).delete('transactions', where: 'id = ?', whereArgs: [id]);
  }
}
