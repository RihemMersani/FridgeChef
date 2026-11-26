
import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';

class RecipeAIService {
  // Modèles Gemini
  static const String primaryModel =
      'gemini-3.5-flash-lite';

  static const String fallbackModel =
      'gemini-3.1-flash-lite';

  // Configuration de la génération
  GenerativeModel createModel(String modelName) {
    return FirebaseAI.googleAI().generativeModel(
      model: modelName,
      generationConfig: GenerationConfig(
        temperature: 0.4,
        maxOutputTokens: 1200,
        responseMimeType: 'application/json',
      ),
    );
  }

  // Vérifier si l'erreur est temporaire
  bool isTemporaryError(Object error) {
    if (error is TimeoutException) {
      return true;
    }

    if (error is FirebaseAIException) {
      final message = error.toString().toLowerCase();

      return message.contains('500') ||
          message.contains('503') ||
          message.contains('internal') ||
          message.contains('unavailable') ||
          message.contains('high demand') ||
          message.contains('deadline expired');
    }

    return false;
  }

  // Appel sécurisé avec un délai maximum
  Future<String> requestRecipe({
    required String modelName,
    required String prompt,
  }) async {
    debugPrint(
      'FridgeChef AI : appel du modèle $modelName',
    );

    final model = createModel(modelName);

    final response = await model.generateContent([
      Content.text(prompt),
    ]).timeout(
      const Duration(seconds: 45),
    );

    final text = response.text;

    if (text == null || text.trim().isEmpty) {
      throw StateError(
        'Le modèle $modelName a retourné '
        'une réponse vide.',
      );
    }

    debugPrint(
      'FridgeChef AI : réponse reçue de $modelName',
    );

    return text;
  }

  // Générer automatiquement des recettes
  Future<String> generateRecipes(
    List<String> ingredients,
  ) async {
    if (ingredients.isEmpty) {
      throw ArgumentError(
        'Votre frigo est vide. '
        'Ajoutez des ingrédients.',
      );
    }

    final ingredientList = ingredients.join('\n- ');

    final prompt = '''
Tu es FridgeChef, un assistant culinaire.

Ingrédients disponibles :
- $ingredientList

Génère exactement 2 recettes simples en français.

Consignes :
- Utilise les ingrédients disponibles en priorité.
- Respecte les quantités indiquées.
- Privilégie les recettes tunisiennes.
- Indique les ingrédients manquants.
- Ne présente pas comme disponible
  un ingrédient absent du frigo.
- Donne des étapes de préparation claires.
- Retourne uniquement un JSON valide.

Structure JSON :
{
  "recipes": [
    {
      "name": "Nom de recette",
      "description": "Description courte",
      "category": "Déjeuner",
      "durationMinutes": 15,
      "difficulty": "Facile",
      "ingredients": [
        {
          "name": "Tomate",
          "quantity": 1,
          "unit": "piece",
          "available": true
        }
      ],
      "steps": [
        "Préparer les ingrédients.",
        "Cuire et servir."
      ]
    }
  ]
}
''';

    debugPrint(
      '===== FRIDGECHEF GEMINI AI =====',
    );

    debugPrint(
      'Ingrédients : ${ingredients.length}',
    );

    Object? lastError;

    // Tentative 1 : modèle principal
    try {
      return await requestRecipe(
        modelName: primaryModel,
        prompt: prompt,
      );
    } catch (e) {
      lastError = e;

      debugPrint(
        'Gemini principal : $e',
      );

      if (!isTemporaryError(e)) {
        rethrow;
      }
    }

    // Attente avant une seconde tentative
    await Future<void>.delayed(
      const Duration(seconds: 3),
    );

    // Tentative 2 : même modèle
    try {
      debugPrint(
        'FridgeChef AI : deuxième tentative...',
      );

      return await requestRecipe(
        modelName: primaryModel,
        prompt: prompt,
      );
    } catch (e) {
      lastError = e;

      debugPrint(
        'Gemini deuxième tentative : $e',
      );

      if (!isTemporaryError(e)) {
        rethrow;
      }
    }

    // Tentative 3 : modèle de secours
    debugPrint(
      'FridgeChef AI : activation du modèle secours.',
    );

    try {
      return await requestRecipe(
        modelName: fallbackModel,
        prompt: prompt,
      );
    } catch (e) {
      lastError = e;

      debugPrint(
        'Gemini secours : $e',
      );
    }

    throw Exception(
      'Impossible de générer les recettes '
      'pour le moment. Les modèles Gemini '
      'sont indisponibles ou la demande '
      'a échoué. Dernière erreur : $lastError',
    );
  }
}
