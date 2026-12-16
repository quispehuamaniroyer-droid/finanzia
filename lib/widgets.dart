import 'package:flutter/material.dart';

import 'models.dart';
import 'state.dart';
import 'util.dart';

class MonthBar extends StatelessWidget {
  final AppState state;
  const MonthBar({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
            onPressed: () => state.changeMonth(-1),
            icon: const Icon(Icons.chevron_left)),
        Text(monthLabel(state.month),
            style: Theme.of(context).textTheme.titleMedium),
        IconButton(
            onPressed: () => state.changeMonth(1),
            icon: const Icon(Icons.chevron_right)),
      ],
    );
  }
}

class MovementTile extends StatelessWidget {
  final Movement m;
  final VoidCallback? onTap;
  const MovementTile({super.key, required this.m, this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = m.isExpense ? Colors.red.shade600 : Colors.green.shade700;
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: color.withAlpha(30),
        child: Icon(iconFor(m.category), color: color),
      ),
      title: Text(m.description.isEmpty ? m.category : m.description),
      subtitle: Text('${m.category} • ${dateLabel(m.date)}'),
      trailing: Text(
        '${m.isExpense ? "-" : "+"}${money(m.amount)}',
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }
}
