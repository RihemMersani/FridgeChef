
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/ingredient_translator.dart';
import '../../../l10n/app_localizations.dart';

import '../models/ingredient.dart';
import '../repositories/ingredient_repository.dart';

class IngredientsScreen extends StatefulWidget {
  const IngredientsScreen({super.key});

  @override
  State<IngredientsScreen> createState() =>
      _IngredientsScreenState();
}

class _IngredientsScreenState extends State<IngredientsScreen> {
  final IngredientRepository repository = IngredientRepository();

  final TextEditingController searchController =
      TextEditingController();

  late final Stream<List<Ingredient>> ingredientsStream;

  String searchQuery = '';

  @override
  void initState() {
    super.initState();

    ingredientsStream = repository.watchIngredients();

    final user = FirebaseAuth.instance.currentUser;

    debugPrint('===== FRIDGECHEF DEBUG =====');
    debugPrint('Utilisateur connecté : ${user != null}');
    debugPrint(
      'Firebase projectId : '
      '${FirebaseFirestore.instance.app.options.projectId}',
    );
    debugPrint('Collection : ingredients');
    debugPrint('============================');
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  String get languageCode =>
      Localizations.localeOf(context).languageCode;

  String localizedText(String fr, String en, String ar) {
    switch (languageCode) {
      case 'en':
        return en;
      case 'ar':
        return ar;
      default:
        return fr;
    }
  }

  IconData getIngredientIcon(String category) {
    switch (category.toLowerCase()) {
      case 'légumes':
        return Icons.eco_outlined;
      case 'fruits':
        return Icons.apple_outlined;
      case 'produits laitiers':
        return Icons.egg_alt_outlined;
      case 'produits animaux':
        return Icons.egg_outlined;
      default:
        return Icons.restaurant_outlined;
    }
  }

  Widget buildIngredientCard(Ingredient ingredient) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDarkMode = theme.brightness == Brightness.dark;

    final cardColor = isDarkMode
        ? colors.surface
        : Colors.white;

    final textColor = isDarkMode
        ? colors.onSurface
        : AppColors.textPrimary;

    final secondaryColor = colors.onSurfaceVariant;

    final primaryColor = isDarkMode
        ? colors.primary
        : AppColors.primary;

    final translatedName = IngredientTranslator.translate(
      ingredient.name,
      languageCode,
    );

    final translatedCategory =
        IngredientTranslator.translateCategory(
      ingredient.category,
      languageCode,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: isDarkMode
            ? Border.all(color: colors.outlineVariant)
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              getIngredientIcon(ingredient.category),
              color: primaryColor,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  translatedName,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  translatedCategory,
                  style: TextStyle(
                    fontSize: 13,
                    color: secondaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDarkMode = theme.brightness == Brightness.dark;

    final backgroundColor = isDarkMode
        ? theme.scaffoldBackgroundColor
        : AppColors.background;

    final searchBackgroundColor = isDarkMode
        ? colors.surface
        : Colors.white;

    final primaryColor = isDarkMode
        ? colors.primary
        : AppColors.primary;

    final textColor = isDarkMode
        ? colors.onSurface
        : AppColors.textPrimary;

    final secondaryColor = colors.onSurfaceVariant;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(
          l10n.ingredients,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: primaryColor,
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: TextField(
                  controller: searchController,
                  textInputAction: TextInputAction.search,
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value.toLowerCase().trim();
                    });
                  },
                  decoration: InputDecoration(
                    hintText: l10n.searchIngredient,
                    hintStyle: TextStyle(color: secondaryColor),
                    prefixIcon: Icon(
                      Icons.search,
                      color: primaryColor,
                    ),
                    suffixIcon: searchQuery.isNotEmpty
                        ? IconButton(
                            tooltip: localizedText(
                              'Effacer la recherche',
                              'Clear search',
                              'مسح البحث',
                            ),
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              searchController.clear();
                              setState(() => searchQuery = '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: searchBackgroundColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: isDarkMode
                          ? BorderSide(color: colors.outlineVariant)
                          : BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: primaryColor,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: StreamBuilder<List<Ingredient>>(
                  stream: ingredientsStream,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      debugPrint(
                        'ERREUR FIRESTORE : ${snapshot.error}',
                      );

                      final error = snapshot.error;
                      String message = error.toString();

                      if (error is FirebaseException) {
                        message =
                            'Code : ${error.code}\n'
                            'Message : ${error.message}';
                      }

                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                size: 48,
                                color: Colors.red,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                l10n.error,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: textColor,
                                ),
                              ),
                              const SizedBox(height: 10),
                              SelectableText(
                                message,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: secondaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    if (!snapshot.hasData) {
                      return Center(
                        child: CircularProgressIndicator(
                          color: primaryColor,
                        ),
                      );
                    }

                    final ingredients = snapshot.data!;

                    // Recherche dans les noms français ET traduits.
                    final filtered = ingredients.where((item) {
                      final translatedName =
                          IngredientTranslator.translate(
                        item.name,
                        languageCode,
                      );

                      final translatedCategory =
                          IngredientTranslator.translateCategory(
                        item.category,
                        languageCode,
                      );

                      return item.name
                              .toLowerCase()
                              .contains(searchQuery) ||
                          item.category
                              .toLowerCase()
                              .contains(searchQuery) ||
                          translatedName
                              .toLowerCase()
                              .contains(searchQuery) ||
                          translatedCategory
                              .toLowerCase()
                              .contains(searchQuery);
                    }).toList();

                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 8,
                          ),
                          child: Text(
                            localizedText(
                              '${filtered.length} ingrédient(s) sur ${ingredients.length}',
                              '${filtered.length} ingredient(s) of ${ingredients.length}',
                              '${filtered.length} مكونات من أصل ${ingredients.length}',
                            ),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                        ),
                        Expanded(
                          child: filtered.isEmpty
                              ? Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.search_off_outlined,
                                        size: 60,
                                        color: primaryColor,
                                      ),
                                      const SizedBox(height: 14),
                                      Text(
                                        l10n.noIngredients,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 17,
                                          fontWeight:
                                              FontWeight.w600,
                                          color: textColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : ListView.builder(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 4,
                                  ),
                                  itemCount: filtered.length,
                                  itemBuilder: (context, index) {
                                    return buildIngredientCard(
                                      filtered[index],
                                    );
                                  },
                                ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
