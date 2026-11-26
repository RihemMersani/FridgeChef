
import 'dart:convert';

class GeneratedRecipeIngredient {
  final String name;
  final double quantity;
  final String unit;
  final bool available;

  const GeneratedRecipeIngredient({
    required this.name,
    required this.quantity,
    required this.unit,
    required this.available,
  });

  factory GeneratedRecipeIngredient.fromMap(
    Map<String, dynamic> data,
  ) {
    return GeneratedRecipeIngredient(
      name: data['name']?.toString() ?? '',
      quantity: (data['quantity'] is num)
          ? (data['quantity'] as num).toDouble()
          : double.tryParse(
                data['quantity']?.toString() ?? '',
              ) ??
              0,
      unit: data['unit']?.toString() ?? '',
      available: data['available'] == true,
    );
  }
}

class GeneratedRecipe {
  final String name;
  final String description;
  final String category;
  final int durationMinutes;
  final String difficulty;
  final List<GeneratedRecipeIngredient> ingredients;
  final List<String> steps;

  const GeneratedRecipe({
    required this.name,
    required this.description,
    required this.category,
    required this.durationMinutes,
    required this.difficulty,
    required this.ingredients,
    required this.steps,
  });

  factory GeneratedRecipe.fromMap(
    Map<String, dynamic> data,
  ) {
    final rawIngredients =
        data['ingredients'] as List<dynamic>? ?? [];

    final rawSteps =
        data['steps'] as List<dynamic>? ?? [];

    return GeneratedRecipe(
      name: data['name']?.toString() ?? 'Recette',
      description:
          data['description']?.toString() ?? '',
      category: data['category']?.toString() ?? '',
      durationMinutes:
          (data['durationMinutes'] as num?)?.toInt() ?? 0,
      difficulty:
          data['difficulty']?.toString() ?? 'Facile',
      ingredients: rawIngredients
          .whereType<Map>()
          .map(
            (item) => GeneratedRecipeIngredient.fromMap(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
      steps: rawSteps
          .whereType<String>()
          .toList(),
    );
  }

  // Convertit la réponse JSON de Gemini
  // en une liste de recettes.
  static List<GeneratedRecipe> fromGeminiResponse(
    String jsonResponse,
  ) {
    final decoded = jsonDecode(jsonResponse);

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
        'La réponse Gemini doit être un objet JSON.',
      );
    }

    final recipesData = decoded['recipes'];

    if (recipesData is! List) {
      throw const FormatException(
        'Le champ recipes est absent ou invalide.',
      );
    }

    final recipes = recipesData
        .whereType<Map>()
        .map(
          (item) => GeneratedRecipe.fromMap(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();

    if (recipes.isEmpty) {
      throw const FormatException(
        'Aucune recette valide trouvée.',
      );
    }

    return recipes;
  }
}
