import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/food_entry.dart';

class ApiService {
  static const _systemPrompt = '''You are a precise nutrition analyst. The user describes food they ate. 
Return ONLY a valid JSON object (no markdown, no explanation) with this exact structure:
{
  "food": "short clean name of the food",
  "calories": number,
  "protein": number (grams),
  "carbs": number (grams),
  "fat": number (grams),
  "fiber": number (grams),
  "sugar": number (grams),
  "note": "one short sentence about this food"
}
All numbers must be realistic estimates. Never return null.''';

  Future<FoodEntry> analyzeFood({
    required String input,
    required String baseUrl,
    required String apiKey,
    required String model,
  }) async {
    final cleanBaseUrl = baseUrl.replaceAll(RegExp(r'/+$'), '');
    final uri = Uri.parse('$cleanBaseUrl/chat/completions');
    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        'model': model,
        'messages': [
          {'role': 'system', 'content': _systemPrompt},
          {'role': 'user', 'content': 'I ate: $input'},
        ],
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('API ${response.statusCode}: ${response.body}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final choices = data['choices'] as List?;
    if (choices == null || choices.isEmpty) {
      throw Exception('No response from API');
    }

    final message = choices[0]['message'] as Map<String, dynamic>;
    final content = message['content'] as String;
    var cleaned = content
        .replaceAll(RegExp(r'<thought>.*?</thought>', dotAll: true), '')
        .replaceAll(RegExp(r'```json'), '')
        .replaceAll(RegExp(r'```'), '')
        .trim();

    final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(cleaned);
    if (jsonMatch == null) {
      throw Exception('No JSON found in response');
    }

    final nutrition = jsonDecode(jsonMatch.group(0)!) as Map<String, dynamic>;

    final now = DateTime.now();
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} ${now.hour >= 12 ? 'PM' : 'AM'}';

    return FoodEntry(
      id: now.millisecondsSinceEpoch,
      time: timeStr,
      raw: input,
      food: nutrition['food'] as String? ?? 'Unknown',
      calories: (nutrition['calories'] as num?)?.toDouble() ?? 0,
      protein: (nutrition['protein'] as num?)?.toDouble() ?? 0,
      carbs: (nutrition['carbs'] as num?)?.toDouble() ?? 0,
      fat: (nutrition['fat'] as num?)?.toDouble() ?? 0,
      fiber: (nutrition['fiber'] as num?)?.toDouble() ?? 0,
      sugar: (nutrition['sugar'] as num?)?.toDouble() ?? 0,
      note: nutrition['note'] as String? ?? '',
    );
  }
}
