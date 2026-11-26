
class IngredientTranslator {
  IngredientTranslator._();

  // Traductions des ingrédients connus.
  // Les clés correspondent aux noms français
  // enregistrés dans Firestore.

  static const Map<String, Map<String, String>>
      _ingredients = {
    'tomate': {
      'fr': 'Tomate',
      'en': 'Tomato',
      'ar': 'طماطم',
    },
    'oeuf': {
      'fr': 'Œuf',
      'en': 'Egg',
      'ar': 'بيض',
    },
    'fromage': {
      'fr': 'Fromage',
      'en': 'Cheese',
      'ar': 'جبن',
    },
    'oignon': {
      'fr': 'Oignon',
      'en': 'Onion',
      'ar': 'بصل',
    },
    'pomme_de_terre': {
      'fr': 'Pomme de terre',
      'en': 'Potato',
      'ar': 'بطاطا',
    },
    'huile_olive': {
      'fr': "Huile d'olive",
      'en': 'Olive oil',
      'ar': 'زيت الزيتون',
    },
    'sel': {
      'fr': 'Sel',
      'en': 'Salt',
      'ar': 'ملح',
    },
    'poivre': {
      'fr': 'Poivre',
      'en': 'Pepper',
      'ar': 'فلفل أسود',
    },
    'lait': {
      'fr': 'Lait',
      'en': 'Milk',
      'ar': 'حليب',
    },
    'beurre': {
      'fr': 'Beurre',
      'en': 'Butter',
      'ar': 'زبدة',
    },
    'farine': {
      'fr': 'Farine',
      'en': 'Flour',
      'ar': 'دقيق',
    },
    'sucre': {
      'fr': 'Sucre',
      'en': 'Sugar',
      'ar': 'سكر',
    },
    'ail': {
      'fr': 'Ail',
      'en': 'Garlic',
      'ar': 'ثوم',
    },
    'carotte': {
      'fr': 'Carotte',
      'en': 'Carrot',
      'ar': 'جزر',
    },
    'poulet': {
      'fr': 'Poulet',
      'en': 'Chicken',
      'ar': 'دجاج',
    },
    'riz': {
      'fr': 'Riz',
      'en': 'Rice',
      'ar': 'أرز',
    },
    'pates': {
      'fr': 'Pâtes',
      'en': 'Pasta',
      'ar': 'معكرونة',
    },
    'thon': {
      'fr': 'Thon',
      'en': 'Tuna',
      'ar': 'تونة',
    },
    'pomme': {
      'fr': 'Pomme',
      'en': 'Apple',
      'ar': 'تفاح',
    },
    'banane': {
      'fr': 'Banane',
      'en': 'Banana',
      'ar': 'موز',
    },
  };

  // Noms alternatifs rencontrés dans Firestore
  // ou dans les réponses de Gemini.
  static const Map<String, String> _aliases = {
    'œuf': 'oeuf',
    'oeufs': 'oeuf',
    'œufs': 'oeuf',
    'egg': 'oeuf',
    'eggs': 'oeuf',

    'tomatoes': 'tomate',
    'tomato': 'tomate',
    'tomates': 'tomate',

    'cheese': 'fromage',

    'onion': 'oignon',
    'onions': 'oignon',
    'oignons': 'oignon',

    'pomme de terre': 'pomme_de_terre',
    'pommes de terre': 'pomme_de_terre',
    'potato': 'pomme_de_terre',
    'potatoes': 'pomme_de_terre',

    "huile d'olive": 'huile_olive',
    'huile d’olive': 'huile_olive',
    'olive oil': 'huile_olive',

    'salt': 'sel',
    'pepper': 'poivre',
    'milk': 'lait',
    'butter': 'beurre',
    'flour': 'farine',
    'sugar': 'sucre',
    'garlic': 'ail',
    'carrots': 'carotte',
    'carrot': 'carotte',
    'chicken': 'poulet',
    'rice': 'riz',
    'pasta': 'pates',
    'tuna': 'thon',
    'apple': 'pomme',
    'banana': 'banane',
  };

  // Traductions des catégories Firestore.
  static const Map<String, Map<String, String>>
      _categories = {
    'legumes': {
      'fr': 'Légumes',
      'en': 'Vegetables',
      'ar': 'خضروات',
    },
    'fruits': {
      'fr': 'Fruits',
      'en': 'Fruits',
      'ar': 'فواكه',
    },
    'produits laitiers': {
      'fr': 'Produits laitiers',
      'en': 'Dairy products',
      'ar': 'منتجات الألبان',
    },
    'produits animaux': {
      'fr': 'Produits animaux',
      'en': 'Animal products',
      'ar': 'منتجات حيوانية',
    },
    'viandes': {
      'fr': 'Viandes',
      'en': 'Meat',
      'ar': 'لحوم',
    },
    'epices': {
      'fr': 'Épices',
      'en': 'Spices',
      'ar': 'توابل',
    },
    'autres': {
      'fr': 'Autres',
      'en': 'Other',
      'ar': 'أخرى',
    },
  };

  // Supprimer les accents et uniformiser les noms.
  static String _normalize(String text) {
    var value = text.trim().toLowerCase();

    const accents = {
      'à': 'a',
      'â': 'a',
      'ä': 'a',
      'é': 'e',
      'è': 'e',
      'ê': 'e',
      'ë': 'e',
      'î': 'i',
      'ï': 'i',
      'ô': 'o',
      'ö': 'o',
      'ù': 'u',
      'û': 'u',
      'ü': 'u',
      'ç': 'c',
      'œ': 'oe',
      '’': "'",
    };

    accents.forEach((accent, replacement) {
      value = value.replaceAll(accent, replacement);
    });

    value = value.replaceAll(
      RegExp(r'\s+'),
      ' ',
    );

    return value;
  }

  // Traduire un ingrédient.
  // Si le nom est inconnu, conserver le texte original.
  static String translate(
    String ingredientName,
    String languageCode,
  ) {
    final normalized = _normalize(ingredientName);

    final key = _aliases[normalized] ??
        normalized.replaceAll(' ', '_');

    final translations = _ingredients[key];

    if (translations == null) {
      return ingredientName;
    }

    return translations[languageCode] ??
        translations['fr'] ??
        ingredientName;
  }

  // Traduire une catégorie Firestore.
  static String translateCategory(
    String category,
    String languageCode,
  ) {
    final normalized = _normalize(category);
    final translations = _categories[normalized];

    if (translations == null) {
      return category;
    }

    return translations[languageCode] ??
        translations['fr'] ??
        category;
  }
}
