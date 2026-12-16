import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class GeminiConfig {
  static const defaultModel = 'gemini-2.5-flash';

  static Future<String> apiKey() async =>
      (await SharedPreferences.getInstance()).getString('gemini_key') ?? '';

  static Future<String> model() async =>
      (await SharedPreferences.getInstance()).getString('gemini_model') ??
      defaultModel;

  static Future<void> save(String key, String model) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('gemini_key', key.trim());
    await p.setString(
        'gemini_model', model.trim().isEmpty ? defaultModel : model.trim());
  }
}

class GeminiException implements Exception {
  final String message;
  GeminiException(this.message);
  @override
  String toString() => message;
}

class GeminiService {
  /// Llamada simple a la API REST de Gemini (nivel gratuito con API key
  /// de Google AI Studio). Devuelve el texto de la respuesta.
  static Future<String> generate({
    required String system,
    required String prompt,
    bool json = false,
  }) async {
    final key = await GeminiConfig.apiKey();
    if (key.isEmpty) {
      throw GeminiException(
          'Falta la API key de Gemini. Ve a Configuración y pégala allí.');
    }
    final model = await GeminiConfig.model();
    final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent');

    final body = {
      'systemInstruction': {
        'parts': [
          {'text': system}
        ]
      },
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': prompt}
          ]
        }
      ],
      if (json) 'generationConfig': {'responseMimeType': 'application/json'},
    };

    http.Response res;
    try {
      res = await http
          .post(uri,
              headers: {
                'Content-Type': 'application/json',
                'x-goog-api-key': key,
              },
              body: jsonEncode(body))
          .timeout(const Duration(seconds: 40));
    } catch (_) {
      throw GeminiException(
          'No se pudo conectar. Revisa tu conexión a internet.');
    }

    if (res.statusCode != 200) {
      String detail = '';
      try {
        detail = jsonDecode(res.body)['error']['message'] as String;
      } catch (_) {}
      if (res.statusCode == 400 || res.statusCode == 403) {
        throw GeminiException(
            'La API key no es válida o no tiene permiso. $detail');
      }
      if (res.statusCode == 429) {
        throw GeminiException(
            'Se alcanzó el límite gratuito de consultas. Espera un momento e inténtalo de nuevo.');
      }
      throw GeminiException('Error ${res.statusCode}. $detail');
    }

    try {
      final data = jsonDecode(res.body);
      final parts = data['candidates'][0]['content']['parts'] as List;
      return parts.map((p) => p['text'] ?? '').join();
    } catch (_) {
      throw GeminiException('La IA no devolvió una respuesta válida.');
    }
  }

  static const _systemAdvisor =
      'Eres FinanzIA, un asistente de finanzas personales para estudiantes y '
      'jóvenes en Perú. Responde siempre en español, de forma clara, breve y '
      'amable, usando soles (S/). Basa tus respuestas SOLO en los datos '
      'financieros que se te dan; si falta información, dilo. Da consejos '
      'prácticos y realistas de ahorro. No inventes cifras.';

  static Future<String> ask(String question, String summary) {
    return generate(
      system: _systemAdvisor,
      prompt: 'DATOS DEL USUARIO:\n$summary\n\nPREGUNTA: $question',
    );
  }

  /// Interpreta frases como "gasté 15 soles en almuerzo" y devuelve un mapa
  /// con type, amount, category, description. Lanza excepción si no puede.
  static Future<Map<String, dynamic>> parseMovement(
      String text, List<String> expenseCats, List<String> incomeCats) async {
    final out = await generate(
      system: 'Extraes datos de movimientos financieros de una frase en '
          'español. Responde SOLO un JSON con las claves: '
          '"type" ("gasto" o "ingreso"), "amount" (número positivo), '
          '"category" (una de las categorías permitidas) y "description" '
          '(texto corto). Si la frase no describe un movimiento, responde '
          '{"error": "no_es_movimiento"}.',
      prompt: 'Categorías de gasto: ${expenseCats.join(", ")}.\n'
          'Categorías de ingreso: ${incomeCats.join(", ")}.\n'
          'Frase: $text',
      json: true,
    );
    final cleaned =
        out.replaceAll('```json', '').replaceAll('```', '').trim();
    final map = jsonDecode(cleaned) as Map<String, dynamic>;
    if (map.containsKey('error')) {
      throw GeminiException(
          'No entendí un movimiento en esa frase. Ejemplo: "gasté 15 soles en almuerzo".');
    }
    return map;
  }
}
