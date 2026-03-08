import 'dart:convert';
import 'package:http/http.dart' as http;

const String apiBaseUrl = 'http://127.0.0.1:5002';

class NutritionData {
  final int bmr;
  final int tdee;
  final int targetCalories;
  final int proteinG;
  final int fatG;
  final int carbsG;
  final int fiberG;

  NutritionData({
    required this.bmr,
    required this.tdee,
    required this.targetCalories,
    required this.proteinG,
    required this.fatG,
    required this.carbsG,
    required this.fiberG,
  });

  factory NutritionData.fromJson(Map<String, dynamic> json) {
    int toInt(dynamic value, [int fallback = 0]) {
      if (value == null) return fallback;
      if (value is int) return value;
      if (value is double) return value.round();
      return int.tryParse(value.toString()) ?? fallback;
    }

    return NutritionData(
      bmr: toInt(json['bmr']),
      tdee: toInt(json['tdee']),
      targetCalories: toInt(json['target_calories']),
      proteinG: toInt(json['protein_g']),
      fatG: toInt(json['fat_g']),
      carbsG: toInt(json['carbs_g']),
      fiberG: toInt(json['fiber_g'], 28),
    );
  }
}

class RecipeRecommendation {
  final String name;
  final int calories;
  final double protein;
  final double fat;
  final double carbs;
  final String cuisine;
  final double score;

  RecipeRecommendation({
    required this.name,
    required this.calories,
    required this.protein,
    required this.fat,
    required this.carbs,
    required this.cuisine,
    required this.score,
  });

  factory RecipeRecommendation.fromJson(Map<String, dynamic> json) {
    double toDouble(dynamic value, [double fallback = 0]) {
      if (value == null) return fallback;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      return double.tryParse(value.toString()) ?? fallback;
    }

    return RecipeRecommendation(
      name: json['name']?.toString() ?? 'Unknown',
      calories: toDouble(json['calories']).round(),
      protein: toDouble(json['protein']),
      fat: toDouble(json['fat']),
      carbs: toDouble(json['carbs']),
      cuisine: json['cuisine']?.toString() ?? 'unknown',
      score: toDouble(json['score']),
    );
  }
}

class RecommendationResponse {
  final bool success;
  final NutritionData nutrition;
  final List<RecipeRecommendation> recommendations;
  final String? message;

  RecommendationResponse({
    required this.success,
    required this.nutrition,
    required this.recommendations,
    this.message,
  });

  factory RecommendationResponse.fromJson(Map<String, dynamic> json) {
    final recommendationsJson = json['recommendations'];
    final recs = recommendationsJson is List
        ? recommendationsJson
            .map(
              (item) => RecipeRecommendation.fromJson(
                item as Map<String, dynamic>,
              ),
            )
            .toList()
        : <RecipeRecommendation>[];

    return RecommendationResponse(
      success: json['success'] == true,
      nutrition: NutritionData.fromJson(
        (json['nutrition'] as Map<String, dynamic>?) ?? {},
      ),
      recommendations: recs,
      message: json['message']?.toString(),
    );
  }
}

class ApiService {
  ApiService._internal();
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  Future<bool> healthCheck() async {
    try {
      final response = await http
          .get(Uri.parse('$apiBaseUrl/health'))
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<RecommendationResponse> getRecommendations({
    required int age,
    required double weight,
    required double height,
    required String gender,
    required String goal,
    required List<String> cuisines,
    required String activityLevel,
    int topK = 5,
  }) async {
    final response = await http
        .post(
          Uri.parse('$apiBaseUrl/api/recommend'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'age': age,
            'weight': weight,
            'height': height,
            'gender': gender,
            'goal': goal,
            'cuisines': cuisines,
            'activity_level': activityLevel,
            'top_k': topK,
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Request failed (${response.statusCode}): ${response.body}');
    }

    return RecommendationResponse.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<List<String>> getCuisines() async {
    final response = await http
        .get(Uri.parse('$apiBaseUrl/api/cuisines'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) return [];

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final cuisines = data['cuisines'];
    if (cuisines is List) {
      return cuisines.map((e) => e.toString()).toList();
    }
    return [];
  }

  Future<Map<String, dynamic>> getStats() async {
    final response = await http
        .get(Uri.parse('$apiBaseUrl/api/stats'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) return {};

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final stats = data['stats'];
    if (stats is Map<String, dynamic>) {
      return stats;
    }
    return {};
  }
}