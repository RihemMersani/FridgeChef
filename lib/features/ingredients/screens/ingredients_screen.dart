
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/app_colors.dart';
import '../models/ingredient.dart';
import '../repositories/ingredient_repository.dart';

class IngredientsScreen extends StatefulWidget {
  const IngredientsScreen({super.key});

  @override
  State<IngredientsScreen> createState() =>
      _IngredientsScreenState();
}

class _IngredientsScreenState extends State<IngredientsScreen> {
  final IngredientRepository repository =
      IngredientRepository();

  final TextEditingController searchController =
      TextEditingController();

  late final Stream<List<Ingredient>> ingredientsStream;

  String searchQuery = '';

  @override
  void initState() {
    super.initState();

    // Écouter les modifications Firestore en temps réel.
    ingredientsStream = repository.watchIngredients();

    // Informations utiles pendant le développement.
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

  // -----------------------------------
  // ICÔNES SELON LA CATÉGORIE
  // -----------------------------------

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

  // -----------------------------------
  // CARTE D'UN INGRÉDIENT
  // -----------------------------------

  Widget buildIngredientCard(Ingredient ingredient) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final isDarkMode =
        theme.brightness == Brightness.dark;

    final cardColor = isDarkMode
        ? colors.surface
        : Colors.white;

    final mainTextColor = isDarkMode
        ? colors.onSurface
        : AppColors.textPrimary;

    final secondaryTextColor = isDarkMode
        ? colors.onSurfaceVariant
        : Colors.grey.shade600;

    final accentColor = isDarkMode
        ? colors.primary
        : AppColors.primary;

    final iconBackgroundColor = isDarkMode
        ? colors.primary.withValues(alpha: 0.15)
        : AppColors.primaryLight.withValues(alpha: 0.25);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: isDarkMode
            ? Border.all(
                color: colors.outlineVariant,
                width: 0.7,
              )
            : null,
      ),
      child: Row(
        children: [
          // Icône de la catégorie
          Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              color: iconBackgroundColor,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              getIngredientIcon(ingredient.category),
              color: accentColor,
              size: 28,
            ),
          ),

          const SizedBox(width: 16),

          // Nom et catégorie
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ingredient.name,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: mainTextColor,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  ingredient.category,
                  style: TextStyle(
                    fontSize: 13,
                    color: secondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // -----------------------------------
  // INTERFACE PRINCIPALE
  // -----------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final isDarkMode =
        theme.brightness == Brightness.dark;

    final backgroundColor = isDarkMode
        ? theme.scaffoldBackgroundColor
        : AppColors.background;

    final searchBackgroundColor = isDarkMode
        ? colors.surface
        : Colors.white;

    final mainTextColor = isDarkMode
        ? colors.onSurface
        : AppColors.textPrimary;

    final secondaryTextColor = isDarkMode
        ? colors.onSurfaceVariant
        : Colors.grey.shade600;

    final accentColor = isDarkMode
        ? colors.primary
        : AppColors.primary;

    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        title: Text(
          'Mes ingrédients',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: accentColor,
          ),
        ),
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 600,
          ),
          child: Column(
            children: [
              // -----------------------------------
              // CHAMP DE RECHERCHE
              // -----------------------------------

              Padding(
                padding: const EdgeInsets.all(20),
                child: TextField(
                  controller: searchController,
                  textInputAction: TextInputAction.search,
                  onChanged: (value) {
                    setState(() {
                      searchQuery =
                          value.toLowerCase().trim();
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Rechercher un ingrédient...',
                    hintStyle: TextStyle(
                      color: secondaryTextColor,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: accentColor,
                    ),
                    suffixIcon: searchQuery.isNotEmpty
                        ? IconButton(
                            tooltip: 'Effacer la recherche',
                            icon: Icon(
                              Icons.clear,
                              color: secondaryTextColor,
                            ),
                            onPressed: () {
                              searchController.clear();

                              setState(() {
                                searchQuery = '';
                              });
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: searchBackgroundColor,
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(16),
                      borderSide: isDarkMode
                          ? BorderSide(
                              color: colors.outlineVariant,
                            )
                          : BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: accentColor,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),

              // -----------------------------------
              // DONNÉES FIRESTORE
              // -----------------------------------

              Expanded(
                child: StreamBuilder<List<Ingredient>>(
                  stream: ingredientsStream,
                  builder: (context, snapshot) {
                    // ---------------------------
                    // ERREUR FIRESTORE
                    // ---------------------------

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

                              const SizedBox(height: 14),

                              Text(
                                'Erreur Firestore',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: mainTextColor,
                                ),
                              ),

                              const SizedBox(height: 10),

                              SelectableText(
                                message,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: secondaryTextColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    // ---------------------------
                    // CHARGEMENT
                    // ---------------------------

                    if (!snapshot.hasData) {
                      return Center(
                        child: CircularProgressIndicator(
                          color: accentColor,
                        ),
                      );
                    }

                    final ingredients = snapshot.data!;

                    // Filtrer par nom ou catégorie.
                    final filtered = ingredients.where((item) {
                      return item.name
                              .toLowerCase()
                              .contains(searchQuery) ||
                          item.category
                              .toLowerCase()
                              .contains(searchQuery);
                    }).toList();

                    return Column(
                      children: [
                        // ---------------------------
                        // COMPTEUR FIRESTORE
                        // ---------------------------

                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 8,
                          ),
                          child: Text(
                            '${filtered.length} ingrédient(s)'
                            ' affiché(s) sur ${ingredients.length}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: accentColor,
                            ),
                          ),
                        ),

                        // ---------------------------
                        // LISTE OU ÉTAT VIDE
                        // ---------------------------

                        Expanded(
                          child: filtered.isEmpty
                              ? Center(
                                  child: Column(
                                    mainAxisSize:
                                        MainAxisSize.min,
                                    children: [
                                      Icon(
                                        searchQuery.isEmpty
                                            ? Icons
                                                .inventory_2_outlined
                                            : Icons
                                                .search_off_outlined,
                                        size: 60,
                                        color: accentColor,
                                      ),

                                      const SizedBox(height: 14),

                                      Text(
                                        searchQuery.isEmpty
                                            ? 'Aucun ingrédient disponible.'
                                            : 'Aucun ingrédient trouvé.',
                                        textAlign:
                                            TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 17,
                                          fontWeight:
                                              FontWeight.w600,
                                          color: mainTextColor,
                                        ),
                                      ),

                                      const SizedBox(height: 8),

                                      Text(
                                        searchQuery.isEmpty
                                            ? 'Le catalogue est vide.'
                                            : 'Essayez un autre nom '
                                                'ou une autre catégorie.',
                                        textAlign:
                                            TextAlign.center,
                                        style: TextStyle(
                                          color: secondaryTextColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : ListView.builder(
                                  padding:
                                      const EdgeInsets.symmetric(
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
