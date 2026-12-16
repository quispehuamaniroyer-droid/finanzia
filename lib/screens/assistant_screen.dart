import 'package:flutter/material.dart';

import '../gemini.dart';
import '../models.dart';
import '../state.dart';
import '../util.dart';

class _Msg {
  final String text;
  final bool fromUser;
  final bool error;
  _Msg(this.text, {required this.fromUser, this.error = false});
}

class AssistantScreen extends StatefulWidget {
  final AppState state;
  const AssistantScreen({super.key, required this.state});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  final List<_Msg> _msgs = [
    _Msg(
        '¡Hola! Soy FinanzIA. Pregúntame por tus gastos, pídeme consejos de ahorro '
        'o cambia a "Registrar" y escribe frases como "gasté 15 soles en almuerzo".',
        fromUser: false),
  ];
  bool _loading = false;
  String _mode = 'preguntar'; // 'preguntar' | 'registrar'

  static const _suggestions = [
    '¿En qué gasto más este mes?',
    '¿Cómo puedo ahorrar más?',
    '¿Voy bien con mis presupuestos?',
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _ctrl.text).trim();
    if (text.isEmpty || _loading) return;
    _ctrl.clear();
    setState(() {
      _msgs.add(_Msg(text, fromUser: true));
      _loading = true;
    });
    _scrollDown();

    try {
      if (_mode == 'registrar') {
        final r = await GeminiService.parseMovement(
            text, expenseCategories, incomeCategories);
        final type = r['type'] == 'ingreso' ? 'ingreso' : 'gasto';
        final amount = (r['amount'] as num).toDouble();
        var cat = (r['category'] ?? '').toString();
        if (!categoriesFor(type).contains(cat)) {
          cat = type == 'gasto' ? 'Otros' : 'Otros ingresos';
        }
        final desc = (r['description'] ?? '').toString();
        await widget.state.addMovement(Movement(
            type: type,
            amount: amount,
            category: cat,
            description: desc,
            date: DateTime.now()));
        setState(() => _msgs.add(_Msg(
            'Listo, registré un $type de ${money(amount)} en "$cat"'
            '${desc.isEmpty ? "" : " ($desc)"}.',
            fromUser: false)));
      } else {
        final answer =
            await GeminiService.ask(text, widget.state.summaryForAi());
        setState(() => _msgs.add(_Msg(answer.trim(), fromUser: false)));
      }
    } on GeminiException catch (e) {
      setState(() => _msgs.add(_Msg(e.message, fromUser: false, error: true)));
    } catch (_) {
      setState(() => _msgs.add(_Msg(
          'No pude procesar eso. Intenta reformular tu mensaje.',
          fromUser: false,
          error: true)));
    } finally {
      setState(() => _loading = false);
      _scrollDown();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Asistente IA')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                    value: 'preguntar',
                    label: Text('Preguntar'),
                    icon: Icon(Icons.chat_bubble_outline)),
                ButtonSegment(
                    value: 'registrar',
                    label: Text('Registrar'),
                    icon: Icon(Icons.edit_note)),
              ],
              selected: {_mode},
              onSelectionChanged: (s) => setState(() => _mode = s.first),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(12),
              itemCount: _msgs.length + (_loading ? 1 : 0),
              itemBuilder: (context, i) {
                if (i == _msgs.length) {
                  return const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.all(8),
                      child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2)),
                    ),
                  );
                }
                final m = _msgs[i];
                return Align(
                  alignment:
                      m.fromUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(12),
                    constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.8),
                    decoration: BoxDecoration(
                      color: m.error
                          ? scheme.errorContainer
                          : m.fromUser
                              ? scheme.primaryContainer
                              : scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: SelectableText(m.text),
                  ),
                );
              },
            ),
          ),
          if (_mode == 'preguntar')
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                children: [
                  for (final s in _suggestions)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(label: Text(s), onPressed: () => _send(s)),
                    ),
                ],
              ),
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: _mode == 'registrar'
                            ? 'Ej: gasté 15 soles en almuerzo'
                            : 'Escribe tu pregunta...',
                        border: const OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(24))),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _loading ? null : () => _send(),
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
