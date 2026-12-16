import 'package:flutter/material.dart';

import '../models.dart';
import '../state.dart';
import '../util.dart';

class AddMovementScreen extends StatefulWidget {
  final AppState state;
  final Movement? editing;
  const AddMovementScreen({super.key, required this.state, this.editing});

  @override
  State<AddMovementScreen> createState() => _AddMovementScreenState();
}

class _AddMovementScreenState extends State<AddMovementScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _type;
  late String _category;
  late DateTime _date;
  late final TextEditingController _amount;
  late final TextEditingController _desc;

  @override
  void initState() {
    super.initState();
    final e = widget.editing;
    _type = e?.type ?? 'gasto';
    _category = e?.category ?? categoriesFor(_type).first;
    _date = e?.date ?? DateTime.now();
    _amount = TextEditingController(text: e == null ? '' : e.amount.toString());
    _desc = TextEditingController(text: e?.description ?? '');
  }

  @override
  void dispose() {
    _amount.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final m = Movement(
      id: widget.editing?.id,
      type: _type,
      amount: double.parse(_amount.text.replaceAll(',', '.')),
      category: _category,
      description: _desc.text.trim(),
      date: _date,
    );
    if (widget.editing == null) {
      await widget.state.addMovement(m);
    } else {
      await widget.state.updateMovement(m);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.editing == null ? 'Nuevo movimiento' : 'Editar movimiento')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'gasto', label: Text('Gasto'), icon: Icon(Icons.arrow_upward)),
                ButtonSegment(value: 'ingreso', label: Text('Ingreso'), icon: Icon(Icons.arrow_downward)),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() {
                _type = s.first;
                _category = categoriesFor(_type).first;
              }),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                  labelText: 'Monto (S/)', border: OutlineInputBorder()),
              validator: (v) {
                final n = double.tryParse((v ?? '').replaceAll(',', '.'));
                if (n == null || n <= 0) return 'Ingresa un monto mayor a 0';
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(
                  labelText: 'Categoría', border: OutlineInputBorder()),
              items: [
                for (final c in categoriesFor(_type))
                  DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _desc,
              decoration: const InputDecoration(
                  labelText: 'Descripción (opcional)',
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today),
              label: Text('Fecha: ${dateLabel(_date)}'),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}
