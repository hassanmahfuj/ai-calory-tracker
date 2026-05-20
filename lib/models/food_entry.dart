import 'dart:convert';

class FoodEntry {
  final int id;
  final String time;
  final String raw;
  final String food;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;
  final double sugar;
  final String note;

  FoodEntry({
    required this.id,
    required this.time,
    required this.raw,
    required this.food,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
    required this.sugar,
    required this.note,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'time': time,
        'raw': raw,
        'food': food,
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'fiber': fiber,
        'sugar': sugar,
        'note': note,
      };

  factory FoodEntry.fromJson(Map<String, dynamic> json) => FoodEntry(
        id: json['id'] as int,
        time: json['time'] as String,
        raw: json['raw'] as String,
        food: json['food'] as String? ?? '',
        calories: (json['calories'] as num?)?.toDouble() ?? 0,
        protein: (json['protein'] as num?)?.toDouble() ?? 0,
        carbs: (json['carbs'] as num?)?.toDouble() ?? 0,
        fat: (json['fat'] as num?)?.toDouble() ?? 0,
        fiber: (json['fiber'] as num?)?.toDouble() ?? 0,
        sugar: (json['sugar'] as num?)?.toDouble() ?? 0,
        note: json['note'] as String? ?? '',
      );

  static Map<String, dynamic> serializeEntries(Map<String, List<FoodEntry>> entries) {
    return entries.map((key, value) => MapEntry(key, value.map((e) => e.toJson()).toList()));
  }

  static Map<String, List<FoodEntry>> deserializeEntries(Map<String, dynamic> json) {
    return json.map((key, value) => MapEntry(
          key,
          (value as List).map((e) => FoodEntry.fromJson(e as Map<String, dynamic>)).toList(),
        ));
  }

  static String encodeEntries(Map<String, List<FoodEntry>> entries) {
    return jsonEncode(serializeEntries(entries));
  }

  static Map<String, List<FoodEntry>> decodeEntries(String data) {
    if (data.isEmpty) return {};
    final decoded = jsonDecode(data) as Map<String, dynamic>;
    return deserializeEntries(decoded);
  }
}

class NutrientTotals {
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;
  final double sugar;

  const NutrientTotals({
    this.calories = 0,
    this.protein = 0,
    this.carbs = 0,
    this.fat = 0,
    this.fiber = 0,
    this.sugar = 0,
  });

  NutrientTotals copyWith({
    double? calories,
    double? protein,
    double? carbs,
    double? fat,
    double? fiber,
    double? sugar,
  }) {
    return NutrientTotals(
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      fiber: fiber ?? this.fiber,
      sugar: sugar ?? this.sugar,
    );
  }

  static NutrientTotals fromEntries(List<FoodEntry> entries) {
    return entries.fold(const NutrientTotals(), (acc, e) => NutrientTotals(
          calories: acc.calories + e.calories,
          protein: acc.protein + e.protein,
          carbs: acc.carbs + e.carbs,
          fat: acc.fat + e.fat,
          fiber: acc.fiber + e.fiber,
          sugar: acc.sugar + e.sugar,
        ));
  }
}
