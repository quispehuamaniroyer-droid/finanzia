import 'package:flutter/material.dart';

import '../state.dart';
import '../widgets.dart';
import 'add_movement_screen.dart';

class MovementsScreen extends StatelessWidget {
  final AppState state;
  const MovementsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final list = state.monthMovements;
        return Scaffold(
          appBar: AppBar(title: const Text('Movimientos')),
          floatingActionButton: FloatingActionButton(
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => AddMovementScreen(state: state))),
            child: const Icon(Icons.add),
          ),
          body: Column(
            children: [
              MonthBar(state: state),
              Expanded(
                child: list.isEmpty
                    ? const Center(child: Text('Sin movimientos en este mes.'))
                    : ListView.builder(
                        itemCount: list.length,
                        itemBuilder: (context, i) {
                          final m = list[i];
                          return Dismissible(
                            key: ValueKey('mov_${m.id}'),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              color: Colors.red,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              child: const Icon(Icons.delete, color: Colors.white),
                            ),
                            confirmDismiss: (_) async {
                              return await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Eliminar movimiento'),
                                  content: const Text('¿Seguro que deseas eliminarlo?'),
                                  actions: [
                                    TextButton(
                                        onPressed: () => Navigator.pop(ctx, false),
                                        child: const Text('Cancelar')),
                                    FilledButton(
                                        onPressed: () => Navigator.pop(ctx, true),
                                        child: const Text('Eliminar')),
                                  ],
                                ),
                              );
                            },
                            onDismissed: (_) => state.deleteMovement(m.id!),
                            child: MovementTile(
                              m: m,
                              onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => AddMovementScreen(
                                          state: state, editing: m))),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
