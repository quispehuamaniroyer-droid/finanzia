import 'package:flutter/material.dart';

import '../gemini.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _key = TextEditingController();
  final _model = TextEditingController();
  bool _hide = true;

  @override
  void initState() {
    super.initState();
    () async {
      _key.text = await GeminiConfig.apiKey();
      _model.text = await GeminiConfig.model();
      if (mounted) setState(() {});
    }();
  }

  @override
  void dispose() {
    _key.dispose();
    _model.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await GeminiConfig.save(_key.text, _model.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Configuración guardada')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Asistente de IA (Gemini)',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          const Text(
              'Para usar el asistente necesitas una API key gratuita de Google AI Studio '
              '(aistudio.google.com → "Get API key"). La clave se guarda solo en este '
              'dispositivo.'),
          const SizedBox(height: 16),
          TextField(
            controller: _key,
            obscureText: _hide,
            decoration: InputDecoration(
              labelText: 'API key de Gemini',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: Icon(_hide ? Icons.visibility : Icons.visibility_off),
                onPressed: () => setState(() => _hide = !_hide),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _model,
            decoration: const InputDecoration(
              labelText: 'Modelo',
              helperText:
                  'Por defecto: ${GeminiConfig.defaultModel}. Cámbialo si Google lo renombra.',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save),
            label: const Text('Guardar'),
          ),
          const Divider(height: 40),
          Text('Privacidad',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          const Text(
              'Tus movimientos se guardan únicamente en tu celular (SQLite). '
              'Solo cuando haces una consulta al asistente, se envía a Gemini un '
              'resumen de tus finanzas del mes para generar la respuesta.'),
        ],
      ),
    );
  }
}
