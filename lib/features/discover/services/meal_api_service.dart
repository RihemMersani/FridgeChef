
import 'dart:convert';

import 'package:http/http.dart' as http;

class ExternalMeal {
  final String id;
  final String name;
  final String imageUrl;
  final String category;
  final String area;
  final String instructions;
  final List<String> ingredients;

  const ExternalMeal({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.category,
    required this.area,
    required this.instructions,
    required this.ingredients,
  });

  factory ExternalMeal.fromJson(Map<String, dynamic> json) {
    final ingredients = <String>[];

    for (var i = 1; i <= 20; i++) {
      final ingredient =
          (json['strIngredient$i'] ?? '').toString().trim();
      final measure =
          (json['strMeasure$i'] ?? '').toString().trim();

      if (ingredient.isNotEmpty) {
        ingredients.add(
          measure.isEmpty ? ingredient : '$measure $ingredient',
        );
      }
    }

    return ExternalMeal(
      id: (json['idMeal'] ?? '').toString(),
      name: (json['strMeal'] ?? '').toString(),
      imageUrl: (json['strMealThumb'] ?? '').toString(),
      category: (json['strCategory'] ?? '').toString(),
      area: (json['strArea'] ?? '').toString(),
      instructions: (json['strInstructions'] ?? '').toString(),
      ingredients: ingredients,
    );
  }
}

class MealApiService {
  static const String _baseUrl =
      'https://www.themealdb.com/api/json/v1/1';

  Future<List<ExternalMeal>> searchMeals(String query) async {
    final search = query.trim();

    if (search.isEmpty) {
      return [];
    }

    final uri = Uri.parse('$_baseUrl/search.php').replace(
      queryParameters: {'s': search},
    );

    final response = await http.get(
      uri,
      headers: {'Accept': 'application/json'},
    ).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid API response');
    }

    final meals = decoded['meals'];

    if (meals == null) {
      return [];
    }

    if (meals is! List) {
      throw const FormatException('Invalid meals format');
    }

    return meals
        .map(
          (item) => ExternalMeal.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
  }
}
