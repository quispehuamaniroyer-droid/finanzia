import 'package:flutter/material.dart';

import '../state.dart';
import '../util.dart';

class GoalsScreen extends StatelessWidget {
  final AppState state;
  const GoalsScreen({super.key, required this.state});

  Future<double?> _askNumber(BuildContext context, String title, String label) async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: label),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Aceptar')),
        ],
      ),
    );
    if (ok != true) return null;
    final v = double.tryParse(ctrl.text.replaceAll(',', '.'));
    return (v == null || v <= 0) ? null : v;
  }

  Future<void> _newGoal(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nueva meta de ahorro'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: nameCtrl,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Nombre (ej. Laptop)')),
            TextField(
                controller: amountCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Monto objetivo (S/)')),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Crear')),
        ],
      ),
    );
    if (ok != true) return;
    final target = double.tryParse(amountCtrl.text.replaceAll(',', '.'));
    if (nameCtrl.text.trim().isEmpty || target == null || target <= 0) return;
    await state.addGoal(nameCtrl.text.trim(), target);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Metas de ahorro')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _newGoal(context),
            icon: const Icon(Icons.add),
            label: const Text('Nueva meta'),
          ),
          body: state.goals.isEmpty
              ? const Center(
                  child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Aún no tienes metas.\nCrea una para empezar a ahorrar.',
                      textAlign: TextAlign.center),
                ))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                  children: [
                    for (final g in state.goals)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Expanded(
                                    child: Text(g.name,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium)),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => state.deleteGoal(g.id!),
                                ),
                              ]),
                              LinearProgressIndicator(
                                  value: g.progress, minHeight: 8),
                              const SizedBox(height: 6),
                              Text(
                                  '${money(g.saved)} de ${money(g.target)} (${(g.progress * 100).round()}%)'),
                              const SizedBox(height: 8),
                              OutlinedButton.icon(
                                onPressed: () async {
                                  final v = await _askNumber(
                                      context, 'Aportar a "${g.name}"', 'Monto (S/)');
                                  if (v != null) await state.addToGoal(g, v);
                                },
                                icon: const Icon(Icons.savings_outlined),
                                label: const Text('Agregar ahorro'),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
        );
      },
    );
  }
}
