import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RecipeAIService {
  static const String primaryModel = 'gemini-3.5-flash-lite';
  static const String fallbackModel = 'gemini-3.1-flash-lite';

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

  bool isTemporaryError(Object error) {
    if (error is TimeoutException) return true;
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

  Future<String> requestRecipe({
    required String modelName,
    required String prompt,
  }) async {
    debugPrint('FridgeChef AI : appel du modèle $modelName');
    final model = createModel(modelName);
    final response = await model.generateContent([
      Content.text(prompt),
    ]).timeout(const Duration(seconds: 45));
    final text = response.text;
    if (text == null || text.trim().isEmpty) {
      throw StateError('Le modèle $modelName a retourné une réponse vide.');
    }
    debugPrint('FridgeChef AI : réponse reçue de $modelName');
    return text;
  }

  String getLanguageName(String languageCode) {
    switch (languageCode) {
      case 'en': return 'English';
      case 'ar': return 'Arabic (العربية)';
      default: return 'French (français)';
    }
  }

  String getLanguageInstructions(String languageCode) {
    switch (languageCode) {
      case 'en':
        return '''Write recipe names, descriptions, categories, difficulty,
        ingredient names and cooking steps in English. Do not translate JSON keys.''';
      case 'ar':
        return '''اكتب أسماء الوصفات والأوصاف والفئات ومستوى الصعوبة
        وأسماء المكونات وخطوات التحضير بالعربية. لا تترجم مفاتيح JSON.''';
      default:
        return '''Écris les noms, descriptions, catégories, difficultés,
        ingrédients et étapes en français. Ne traduis pas les clés JSON.''';
    }
  }

  Future<String> generateRecipes(
    List<String> ingredients, {
    String languageCode = 'fr',
  }) async {
    if (ingredients.isEmpty) {
      throw ArgumentError('Votre frigo est vide. Ajoutez des ingrédients.');
    }

    // Settings reads/writes these same local preference keys.
    final prefs = await SharedPreferences.getInstance();
    final portions = (prefs.getInt('fridgechef_recipe_portions') ?? 2).clamp(1, 8);
    final savedDiet = prefs.getString('fridgechef_recipe_diet') ?? 'all';
    final diet = const ['all', 'vegetarian', 'vegan'].contains(savedDiet)
        ? savedDiet : 'all';
    final dietRule = switch (diet) {
      'vegetarian' => 'Vegetarian only: no meat, fish, or seafood.',
      'vegan' => 'Vegan only: no meat, fish, seafood, eggs, dairy, or honey.',
      _ => 'No dietary restrictions.',
    };
    final selectedLanguage = const ['fr', 'en', 'ar'].contains(languageCode)
        ? languageCode : 'fr';
    final ingredientList = ingredients.map((x) => '- $x').join('\n');

    final prompt = '''
Tu es FridgeChef, un assistant culinaire spécialisé dans les recettes
simples et, de préférence, tunisiennes.

TARGET LANGUAGE: ${getLanguageName(selectedLanguage)}
${getLanguageInstructions(selectedLanguage)}

INGRÉDIENTS DU FRIGO :
$ingredientList

PREFERENCES ENREGISTRÉES :
- Nombre de personnes : $portions
- Restriction alimentaire : $dietRule
- Génère exactement 2 recettes compatibles avec cette restriction.
- Adapte les quantités pour $portions personne(s).
- Si le frigo contient des ingrédients incompatibles, ne les utilise pas.
- Respecte les quantités du frigo; ne déclare pas disponible un
  ingrédient absent ou en quantité insuffisante.
- Ne transforme pas une quantité inconnue en disponibilité certaine.
- Indique les ingrédients manquants avec available=false.
- Privilégie les recettes tunisiennes et les étapes courtes et claires.

CONTRAT JSON STRICT :
Retourne uniquement un objet JSON valide, sans Markdown, avec EXACTEMENT
2 éléments dans "recipes". Utilise les clés et les types suivants :
{
  "recipes": [
    {
      "name": "Name in target language",
      "description": "Description in target language",
      "category": "Category in target language",
      "durationMinutes": 15,
      "difficulty": "Difficulty in target language",
      "ingredients": [
        {
          "name": "Ingredient in target language",
          "quantity": 1,
          "unit": "piece",
          "available": true
        }
      ],
      "steps": [
        "Step one in target language",
        "Step two in target language"
      ]
    }
  ]
}

IMPORTANT :
- Ne traduis jamais les clés du JSON.
- durationMinutes est un entier, quantity est un nombre,
  available est un booléen, steps est un tableau de chaînes.
- Les seules unités sont "piece", "g", "ml". Ne traduis pas les unités.
- Tous les autres textes doivent être dans la langue cible.
- Le contenu JSON montré ci-dessus est uniquement un exemple de structure.
''';

    debugPrint('===== FRIDGECHEF GEMINI AI =====');
    debugPrint('Langue : $selectedLanguage');
    debugPrint('Nombre de personnes : $portions | Régime : $diet');
    debugPrint('Ingrédients : ${ingredients.length}');

    Object? lastError;
    try {
      return await requestRecipe(modelName: primaryModel, prompt: prompt);
    } catch (e) {
      lastError = e;
      debugPrint('Gemini principal : $e');
      if (!isTemporaryError(e)) rethrow;
    }

    await Future<void>.delayed(const Duration(seconds: 3));

    try {
      debugPrint('FridgeChef AI : deuxième tentative...');
      return await requestRecipe(modelName: primaryModel, prompt: prompt);
    } catch (e) {
      lastError = e;
      debugPrint('Gemini deuxième tentative : $e');
      if (!isTemporaryError(e)) rethrow;
    }

    debugPrint('FridgeChef AI : activation du modèle secours.');
    try {
      return await requestRecipe(modelName: fallbackModel, prompt: prompt);
    } catch (e) {
      lastError = e;
      debugPrint('Gemini secours : $e');
    }

    throw Exception('Impossible de générer les recettes pour le moment. '
        'Dernière erreur : $lastError');
  }
}
