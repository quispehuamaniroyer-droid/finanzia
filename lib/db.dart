import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'models.dart';

class AppDb {
  AppDb._();
  static final AppDb instance = AppDb._();

  Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    final path = p.join(await getDatabasesPath(), 'finanzia.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (d, v) async {
        await d.execute('''
          CREATE TABLE movimientos(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            type TEXT NOT NULL,
            amount REAL NOT NULL,
            category TEXT NOT NULL,
            description TEXT,
            date INTEGER NOT NULL
          )''');
        await d.execute('''
          CREATE TABLE presupuestos(
            category TEXT PRIMARY KEY,
            amount REAL NOT NULL
          )''');
        await d.execute('''
          CREATE TABLE metas(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            target REAL NOT NULL,
            saved REAL NOT NULL DEFAULT 0
          )''');
      },
    );
    return _db!;
  }

  // ---- Movimientos ----
  Future<List<Movement>> movements() async {
    final d = await db;
    final rows = await d.query('movimientos', orderBy: 'date DESC, id DESC');
    return rows.map(Movement.fromMap).toList();
  }

  Future<void> insertMovement(Movement m) async {
    final d = await db;
    await d.insert('movimientos', m.toMap());
  }

  Future<void> updateMovement(Movement m) async {
    final d = await db;
    await d.update('movimientos', m.toMap(), where: 'id = ?', whereArgs: [m.id]);
  }

  Future<void> deleteMovement(int id) async {
    final d = await db;
    await d.delete('movimientos', where: 'id = ?', whereArgs: [id]);
  }

  // ---- Presupuestos ----
  Future<Map<String, double>> budgets() async {
    final d = await db;
    final rows = await d.query('presupuestos');
    return {
      for (final r in rows) r['category'] as String: (r['amount'] as num).toDouble()
    };
  }

  Future<void> setBudget(String category, double amount) async {
    final d = await db;
    if (amount <= 0) {
      await d.delete('presupuestos', where: 'category = ?', whereArgs: [category]);
    } else {
      await d.insert('presupuestos', {'category': category, 'amount': amount},
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  // ---- Metas ----
  Future<List<Goal>> goals() async {
    final d = await db;
    final rows = await d.query('metas', orderBy: 'id DESC');
    return rows.map(Goal.fromMap).toList();
  }

  Future<void> insertGoal(Goal g) async {
    final d = await db;
    await d.insert('metas', g.toMap());
  }

  Future<void> updateGoalSaved(int id, double saved) async {
    final d = await db;
    await d.update('metas', {'saved': saved}, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteGoal(int id) async {
    final d = await db;
    await d.delete('metas', where: 'id = ?', whereArgs: [id]);
  }
}
