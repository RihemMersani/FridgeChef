
import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';

class RecipeAIService {
  // =========================================
  // MODÈLES GEMINI
  // =========================================

  static const String primaryModel =
      'gemini-3.5-flash-lite';

  static const String fallbackModel =
      'gemini-3.1-flash-lite';

  // =========================================
  // CONFIGURATION DE GEMINI
  // =========================================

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

  // =========================================
  // GESTION DES ERREURS TEMPORAIRES
  // =========================================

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

  // =========================================
  // LANGUES DISPONIBLES
  // =========================================

  String getLanguageName(String languageCode) {
    switch (languageCode) {
      case 'en':
        return 'English';

      case 'ar':
        return 'Arabic (العربية)';

      case 'fr':
      default:
        return 'French (français)';
    }
  }

  // Instructions linguistiques pour Gemini.
  String getLanguageInstructions(String languageCode) {
    switch (languageCode) {
      case 'en':
        return '''
LANGUAGE REQUIREMENT:
- Write all human-readable recipe content in English.
- Recipe names must be in English.
- Descriptions must be in English.
- Categories must be in English.
- Difficulty must be in English (Easy, Medium, Hard).
- Ingredient names must be in English.
- Preparation steps must be in English.
- Keep the JSON property names exactly as specified.
- Do not translate JSON keys or measurement units.
''';

      case 'ar':
        return '''
متطلبات اللغة:
- اكتب جميع محتويات الوصفات باللغة العربية.
- أسماء الوصفات باللغة العربية.
- الأوصاف باللغة العربية.
- أصناف الوصفات باللغة العربية.
- مستوى الصعوبة باللغة العربية (سهل، متوسط، صعب).
- أسماء المكونات باللغة العربية.
- خطوات التحضير باللغة العربية الواضحة.
- لا تترجم أسماء مفاتيح JSON.
- احتفظ بوحدات القياس التقنية كما هي.
- لا تكتب النصوص الوصفية بالفرنسية أو الإنجليزية.
''';

      case 'fr':
      default:
        return '''
CONSIGNES DE LANGUE :
- Écris toutes les recettes en français.
- Les noms et descriptions doivent être en français.
- Les catégories doivent être en français.
- La difficulté doit être en français.
- Les noms d'ingrédients doivent être en français.
- Les étapes de préparation doivent être en français.
- Ne traduis jamais les clés JSON.
- Conserve les unités techniques demandées.
''';
    }
  }

  // =========================================
  // APPEL GEMINI AVEC TIMEOUT
  // =========================================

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

  // =========================================
  // GÉNÉRATION MULTILINGUE DES RECETTES
  // =========================================

  Future<String> generateRecipes(
    List<String> ingredients, {
    String languageCode = 'fr',
  }) async {
    if (ingredients.isEmpty) {
      throw ArgumentError(
        'Votre frigo est vide. '
        'Ajoutez des ingrédients.',
      );
    }

    // Limiter aux langues prises en charge.
    const supportedLanguages = ['fr', 'en', 'ar'];

    final selectedLanguage =
        supportedLanguages.contains(languageCode)
            ? languageCode
            : 'fr';

    final languageName =
        getLanguageName(selectedLanguage);

    final languageInstructions =
        getLanguageInstructions(selectedLanguage);

    final ingredientList = ingredients
        .map((ingredient) => '- $ingredient')
        .join('\n');

    // =====================================
    // PROMPT GEMINI
    // =====================================

    final prompt = '''
Tu es FridgeChef, un assistant culinaire intelligent
spécialisé dans les recettes simples et tunisiennes.

TARGET LANGUAGE: $languageName

$languageInstructions

INGRÉDIENTS DISPONIBLES DANS LE FRIGO :
$ingredientList

IMPORTANT :
Les ingrédients ci-dessus peuvent être écrits en français,
même si la langue demandée est l'anglais ou l'arabe.

Tu dois comprendre leurs noms et leurs quantités,
puis traduire les noms des ingrédients dans la langue cible.

GÉNÉRATION :
Génère exactement 2 recettes simples.

RÈGLES CULINAIRES :
1. Utilise les ingrédients disponibles en priorité.
2. Respecte les quantités indiquées dans le frigo.
3. Privilégie les recettes tunisiennes.
4. Indique les ingrédients manquants si nécessaire.
5. Ne présente pas comme disponible un ingrédient absent.
6. Un ingrédient est disponible uniquement si sa quantité
   dans le frigo est suffisante pour la recette.
7. Si les unités ne permettent pas une comparaison fiable,
   ne suppose pas que la quantité est suffisante.
8. Donne des étapes de préparation claires et ordonnées.
9. Les recettes doivent être réalisables et cohérentes.
10. Retourne uniquement un objet JSON valide.

RÈGLES JSON OBLIGATOIRES :
- Conserve exactement les noms des clés JSON.
- Ne traduis jamais les clés JSON.
- Le tableau principal doit s'appeler "recipes".
- "durationMinutes" doit être un entier.
- "quantity" doit être un nombre.
- "available" doit être un booléen.
- "steps" doit être un tableau de chaînes.
- Ne retourne aucun texte en dehors du JSON.
- Ne retourne aucun bloc Markdown.
- Utilise des nombres JSON avec un point décimal.
- Utilise les unités canoniques :
  "piece", "g", "ml".
- Ne traduis pas les valeurs de "unit".
- Les textes affichés à l'utilisateur doivent
  être rédigés dans la langue cible.

STRUCTURE JSON EXACTE :

{
  "recipes": [
    {
      "name": "Recipe name in the target language",
      "description": "Short description in the target language",
      "category": "Category in the target language",
      "durationMinutes": 15,
      "difficulty": "Difficulty in the target language",
      "ingredients": [
        {
          "name": "Ingredient name in the target language",
          "quantity": 1,
          "unit": "piece",
          "available": true
        }
      ],
      "steps": [
        "First preparation step in the target language.",
        "Second preparation step in the target language."
      ]
    }
  ]
}

REMARQUE :
Les textes de l'exemple JSON sont uniquement des
indications de structure. Tu dois produire les vraies
recettes dans la langue cible : $languageName.

Le JSON final doit contenir exactement 2 recettes.
''';

    debugPrint(
      '===== FRIDGECHEF GEMINI AI =====',
    );

    debugPrint(
      'Langue sélectionnée : $selectedLanguage',
    );

    debugPrint(
      'Ingrédients : ${ingredients.length}',
    );

    Object? lastError;

    // =====================================
    // TENTATIVE 1 : MODÈLE PRINCIPAL
    // =====================================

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

    // =====================================
    // ATTENTE AVANT NOUVEL ESSAI
    // =====================================

    await Future<void>.delayed(
      const Duration(seconds: 3),
    );

    // =====================================
    // TENTATIVE 2 : MODÈLE PRINCIPAL
    // =====================================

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

    // =====================================
    // TENTATIVE 3 : MODÈLE DE SECOURS
    // =====================================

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
