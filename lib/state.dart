import 'package:flutter/foundation.dart';

import 'db.dart';
import 'models.dart';
import 'util.dart';

class AppState extends ChangeNotifier {
  final _db = AppDb.instance;

  List<Movement> movements = [];
  Map<String, double> budgets = {};
  List<Goal> goals = [];
  DateTime month = DateTime(DateTime.now().year, DateTime.now().month);

  Future<void> load() async {
    movements = await _db.movements();
    budgets = await _db.budgets();
    goals = await _db.goals();
    notifyListeners();
  }

  void changeMonth(int delta) {
    month = DateTime(month.year, month.month + delta);
    notifyListeners();
  }

  bool _inMonth(Movement m, DateTime mo) =>
      m.date.year == mo.year && m.date.month == mo.month;

  List<Movement> get monthMovements =>
      movements.where((m) => _inMonth(m, month)).toList();

  double totalFor(DateTime mo, String type) => movements
      .where((m) => _inMonth(m, mo) && m.type == type)
      .fold(0.0, (a, m) => a + m.amount);

  double get monthIncome => totalFor(month, 'ingreso');
  double get monthExpense => totalFor(month, 'gasto');

  double get balance => movements.fold(
      0.0, (a, m) => a + (m.isExpense ? -m.amount : m.amount));

  Map<String, double> get expenseByCategory {
    final r = <String, double>{};
    for (final m in monthMovements.where((m) => m.isExpense)) {
      r[m.category] = (r[m.category] ?? 0) + m.amount;
    }
    return r;
  }

  /// Categorías cuyo gasto del mes llegó al 80% o más del presupuesto.
  List<String> get budgetAlerts {
    final spent = expenseByCategory;
    final out = <String>[];
    budgets.forEach((cat, limit) {
      final s = spent[cat] ?? 0;
      if (limit > 0 && s >= limit * 0.8) {
        final pct = (s / limit * 100).round();
        out.add(s >= limit
            ? '$cat: superaste tu presupuesto ($pct%)'
            : '$cat: llevas el $pct% de tu presupuesto');
      }
    });
    return out;
  }

  // ---- Acciones ----
  Future<void> addMovement(Movement m) async {
    await _db.insertMovement(m);
    await load();
  }

  Future<void> updateMovement(Movement m) async {
    await _db.updateMovement(m);
    await load();
  }

  Future<void> deleteMovement(int id) async {
    await _db.deleteMovement(id);
    await load();
  }

  Future<void> setBudget(String cat, double amount) async {
    await _db.setBudget(cat, amount);
    await load();
  }

  Future<void> addGoal(String name, double target) async {
    await _db.insertGoal(Goal(name: name, target: target));
    await load();
  }

  Future<void> addToGoal(Goal g, double amount) async {
    await _db.updateGoalSaved(g.id!, g.saved + amount);
    await load();
  }

  Future<void> deleteGoal(int id) async {
    await _db.deleteGoal(id);
    await load();
  }

  /// Resumen en texto que se envía a la IA como contexto.
  String summaryForAi() {
    final b = StringBuffer();
    b.writeln('Mes: ${monthLabel(month)}. Moneda: soles peruanos (S/).');
    b.writeln('Ingresos del mes: ${money(monthIncome)}');
    b.writeln('Gastos del mes: ${money(monthExpense)}');
    b.writeln('Saldo total acumulado: ${money(balance)}');
    final byCat = expenseByCategory;
    if (byCat.isEmpty) {
      b.writeln('Gastos por categoría: (sin gastos este mes)');
    } else {
      b.writeln('Gastos por categoría (gastado / presupuesto):');
      byCat.forEach((c, v) {
        final lim = budgets[c];
        b.writeln('- $c: ${money(v)} / ${lim == null ? "sin presupuesto" : money(lim)}');
      });
    }
    final sinGasto = budgets.keys.where((c) => !byCat.containsKey(c));
    for (final c in sinGasto) {
      b.writeln('- $c: ${money(0)} / ${money(budgets[c]!)}');
    }
    if (goals.isNotEmpty) {
      b.writeln('Metas de ahorro:');
      for (final g in goals) {
        b.writeln('- ${g.name}: ${money(g.saved)} de ${money(g.target)}');
      }
    }
    final recent = monthMovements.take(15);
    if (recent.isNotEmpty) {
      b.writeln('Últimos movimientos del mes:');
      for (final m in recent) {
        b.writeln(
            '- ${dateLabel(m.date)} ${m.type} ${money(m.amount)} [${m.category}] ${m.description}');
      }
    }
    return b.toString();
  }
}
