import 'package:flutter/material.dart';

import '../state.dart';
import '../util.dart';
import '../widgets.dart';
import 'add_movement_screen.dart';
import 'goals_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  final AppState state;
  const HomeScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final alerts = state.budgetAlerts;
        final recent = state.monthMovements.take(5).toList();
        return Scaffold(
          appBar: AppBar(
            title: const Text('FinanzIA'),
            actions: [
              IconButton(
                tooltip: 'Metas de ahorro',
                icon: const Icon(Icons.flag_outlined),
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => GoalsScreen(state: state))),
              ),
              IconButton(
                tooltip: 'Configuración',
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen())),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => AddMovementScreen(state: state))),
            icon: const Icon(Icons.add),
            label: const Text('Nuevo'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: scheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Saldo total',
                          style: TextStyle(color: scheme.onPrimaryContainer)),
                      const SizedBox(height: 4),
                      Text(money(state.balance),
                          style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: scheme.onPrimaryContainer)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              MonthBar(state: state),
              Row(
                children: [
                  Expanded(
                      child: _SummaryCard(
                          label: 'Ingresos',
                          value: state.monthIncome,
                          color: Colors.green.shade700,
                          icon: Icons.arrow_downward)),
                  const SizedBox(width: 12),
                  Expanded(
                      child: _SummaryCard(
                          label: 'Gastos',
                          value: state.monthExpense,
                          color: Colors.red.shade600,
                          icon: Icons.arrow_upward)),
                ],
              ),
              if (alerts.isNotEmpty) ...[
                const SizedBox(height: 12),
                Card(
                  color: Colors.orange.shade100,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Icon(Icons.warning_amber, color: Colors.orange.shade900),
                          const SizedBox(width: 8),
                          Text('Alertas de presupuesto',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange.shade900)),
                        ]),
                        const SizedBox(height: 6),
                        for (final a in alerts)
                          Text('• $a',
                              style: TextStyle(color: Colors.orange.shade900)),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Text('Últimos movimientos',
                  style: Theme.of(context).textTheme.titleMedium),
              if (recent.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                      child: Text('Aún no hay movimientos este mes.\nToca "Nuevo" para registrar uno.',
                          textAlign: TextAlign.center)),
                )
              else
                for (final m in recent) MovementTile(m: m),
              const SizedBox(height: 80),
            ],
          ),
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final IconData icon;
  const _SummaryCard(
      {required this.label,
      required this.value,
      required this.color,
      required this.icon});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 4),
              Text(label),
            ]),
            const SizedBox(height: 6),
            Text(money(value),
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }
}
