import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../state.dart';
import '../util.dart';
import '../widgets.dart';

class ReportsScreen extends StatelessWidget {
  final AppState state;
  const ReportsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final byCat = state.expenseByCategory;
        final entries = byCat.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        final total = state.monthExpense;

        // Últimos 6 meses
        final months = List.generate(
            6, (i) => DateTime(state.month.year, state.month.month - 5 + i));
        double maxY = 1;
        final groups = <BarChartGroupData>[];
        for (var i = 0; i < months.length; i++) {
          final inc = state.totalFor(months[i], 'ingreso');
          final exp = state.totalFor(months[i], 'gasto');
          if (inc > maxY) maxY = inc;
          if (exp > maxY) maxY = exp;
          groups.add(BarChartGroupData(x: i, barsSpace: 4, barRods: [
            BarChartRodData(
                toY: inc, color: Colors.green.shade600, width: 10),
            BarChartRodData(toY: exp, color: Colors.red.shade500, width: 10),
          ]));
        }

        return Scaffold(
          appBar: AppBar(title: const Text('Reportes y estadísticas')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              MonthBar(state: state),
              Text('Gastos por categoría',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (entries.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('No hay gastos en este mes.')),
                )
              else ...[
                SizedBox(
                  height: 220,
                  child: PieChart(PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 40,
                    sections: [
                      for (var i = 0; i < entries.length; i++)
                        PieChartSectionData(
                          value: entries[i].value,
                          color: chartColors[i % chartColors.length],
                          radius: 60,
                          title:
                              '${(entries[i].value / total * 100).round()}%',
                          titleStyle: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13),
                        ),
                    ],
                  )),
                ),
                const SizedBox(height: 8),
                for (var i = 0; i < entries.length; i++)
                  ListTile(
                    dense: true,
                    leading: CircleAvatar(
                        radius: 8,
                        backgroundColor: chartColors[i % chartColors.length]),
                    title: Text(entries[i].key),
                    trailing: Text(money(entries[i].value)),
                  ),
              ],
              const Divider(height: 32),
              Text('Ingresos vs. gastos (6 meses)',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Row(children: [
                Icon(Icons.circle, size: 12, color: Colors.green.shade600),
                const Text(' Ingresos   '),
                Icon(Icons.circle, size: 12, color: Colors.red.shade500),
                const Text(' Gastos'),
              ]),
              const SizedBox(height: 12),
              SizedBox(
                height: 220,
                child: BarChart(BarChartData(
                  maxY: maxY * 1.2,
                  barGroups: groups,
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (v, meta) {
                          final d = months[v.toInt()];
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(DateFormat('MMM', 'es').format(d),
                                style: const TextStyle(fontSize: 11)),
                          );
                        },
                      ),
                    ),
                  ),
                )),
              ),
              const Divider(height: 32),
              Text('Resumen del mes',
                  style: Theme.of(context).textTheme.titleMedium),
              ListTile(
                  title: const Text('Ingresos'),
                  trailing: Text(money(state.monthIncome))),
              ListTile(
                  title: const Text('Gastos'),
                  trailing: Text(money(state.monthExpense))),
              ListTile(
                  title: const Text('Ahorro del mes'),
                  trailing:
                      Text(money(state.monthIncome - state.monthExpense))),
            ],
          ),
        );
      },
    );
  }
}
