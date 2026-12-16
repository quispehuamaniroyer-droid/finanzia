import 'package:flutter/material.dart';

import '../state.dart';
import '../util.dart';
import '../widgets.dart';

class BudgetsScreen extends StatelessWidget {
  final AppState state;
  const BudgetsScreen({super.key, required this.state});

  Future<void> _edit(BuildContext context, String cat) async {
    final ctrl = TextEditingController(
        text: state.budgets[cat]?.toStringAsFixed(2) ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Presupuesto de $cat'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
              labelText: 'Límite mensual (S/)',
              helperText: 'Deja 0 para quitar el presupuesto'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Guardar')),
        ],
      ),
    );
    if (ok == true) {
      final v = double.tryParse(ctrl.text.replaceAll(',', '.')) ?? 0;
      await state.setBudget(cat, v);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final spent = state.expenseByCategory;
        return Scaffold(
          appBar: AppBar(title: const Text('Presupuestos')),
          body: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              MonthBar(state: state),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text('Toca una categoría para definir su límite mensual.'),
              ),
              const SizedBox(height: 8),
              for (final cat in expenseCategories)
                _BudgetTile(
                  category: cat,
                  spent: spent[cat] ?? 0,
                  limit: state.budgets[cat],
                  onTap: () => _edit(context, cat),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _BudgetTile extends StatelessWidget {
  final String category;
  final double spent;
  final double? limit;
  final VoidCallback onTap;
  const _BudgetTile(
      {required this.category,
      required this.spent,
      required this.limit,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final hasLimit = limit != null && limit! > 0;
    final pct = hasLimit ? spent / limit! : 0.0;
    final color = pct >= 1
        ? Colors.red.shade600
        : pct >= 0.8
            ? Colors.orange.shade700
            : Colors.green.shade700;
    return ListTile(
      onTap: onTap,
      leading: Icon(iconFor(category)),
      title: Text(category),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          if (hasLimit)
            LinearProgressIndicator(
                value: pct.clamp(0.0, 1.0), color: color, minHeight: 6)
          else
            const Text('Sin presupuesto definido'),
          const SizedBox(height: 4),
          Text(hasLimit
              ? '${money(spent)} de ${money(limit!)} (${(pct * 100).round()}%)'
              : 'Gastado: ${money(spent)}'),
        ],
      ),
      trailing: const Icon(Icons.edit_outlined),
    );
  }
}
