import 'package:path/path.dart';
import 'package:splitexpenses_app/Models/Group_Model/group_model.dart';
import 'package:sqflite/sqflite.dart';

import '../Models/Expense_Model/expense_model.dart';
import '../Models/Expense_Split_Model/expense_split_model.dart';

class DbService {
  static final DbService instance = DbService._init();
  static Database? _database;

  DbService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('split_expense.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createTables);
  }

  Future<void> _createTables(Database db, int version) async {


    await db.execute('''
  CREATE TABLE users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT,
    groupId INTEGER
  )
''');

    await db.execute('''
      CREATE TABLE groups (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL
      );
    ''');


    await db.execute('''
  CREATE TABLE expenses (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    group_id INTEGER,
    title TEXT,
    userId INTEGER,
    amount REAL,
    paid_by TEXT,
    datetime TEXT,
    groupName TEXT,
    usersId TEXT,
    FOREIGN KEY(group_id) REFERENCES groups(id),
    FOREIGN KEY(userId) REFERENCES groups(id),
    FOREIGN KEY(paid_by) REFERENCES users(id)
  );
''');

    await db.execute('''
      CREATE TABLE expense_splits (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        expense_id INTEGER,
        user_id INTEGER,
        amount REAL,
        userIds TEXT,
        FOREIGN KEY(expense_id) REFERENCES expenses(id),
        FOREIGN KEY(user_id) REFERENCES users(id)
      );
    ''');

  }


  Future<void> insertSplit(Map<String, dynamic> row) async {
    final db = await database;
    await db.insert('groups', row);
  }
  Future<void> insertUser(Map<String, dynamic> row) async {
    final db = await database;
    await db.insert('users', row);
  }

  Future<int> insertExpenses(Map<String, dynamic> row) async {
    final db = await database;
    return await db.insert('expenses', row);
  }

  Future<int> insertExpenseSplit(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert('expense_splits', data);
  }


  Future<List<Map<String, dynamic>>> getSplit() async {
    Database db = await database;
    return await db.query('groups');
  }
  Future<List<Map<String, dynamic>>> getUser() async {
    Database db = await database;
    return await db.query('users');
  }
  Future<List<Map<String, dynamic>>> getExpenses() async {
    Database db = await database;
    return await db.query('expenses');
  }

  Future<List<Map<String, dynamic>>> getUsersByGroupId(int groupId) async {
    final db = await database;
    return await db.query(
      'users',
      where: 'groupId = ?',
      whereArgs: [groupId],
    );
  }
  Future<List<ExpenseModel>> getExpensesByGroup(int groupId) async {
    final db = await database;
    final maps = await db.query('expenses', where: 'group_Id = ?', whereArgs: [groupId]);
    return maps.map((e) => ExpenseModel.fromMap(e)).toList();
  }
  //
  // Future<List<ExpenseSplitModel>> getExpenseSplitsByExpenseId(int expenseId) async {
  //   final db = await database;
  //   final List<Map<String, dynamic>> maps = await db.query(
  //     'expense_splits',
  //     where: 'expense_Id = ?',
  //     whereArgs: [expenseId],
  //   );
  //
  //   return List.generate(maps.length, (i) => ExpenseSplitModel.fromMap(maps[i]));
  // }
  Future<List<ExpenseSplitModel>> getExpenseSplitsByExpenseId(int expenseId) async {
    final db = await instance.database;
    final result = await db.query(
      'expense_splits',
      where: 'expense_id = ?',
      whereArgs: [expenseId],
    );
    print(" DB: Found ${result.length} splits for expense $expenseId");
    return result.map((e) => ExpenseSplitModel.fromMap(e)).toList();
  }


}






