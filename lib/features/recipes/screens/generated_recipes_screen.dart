
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../models/generated_recipe.dart';

class GeneratedRecipesScreen extends StatelessWidget {
  final List<GeneratedRecipe> recipes;

  const GeneratedRecipesScreen({
    super.key,
    required this.recipes,
  });

  // -----------------------------------
  // COULEURS SELON LE THÈME
  // -----------------------------------

  bool isDarkMode(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }

  Color backgroundColor(BuildContext context) {
    final theme = Theme.of(context);

    return isDarkMode(context)
        ? theme.scaffoldBackgroundColor
        : AppColors.background;
  }

  Color cardColor(BuildContext context) {
    return isDarkMode(context)
        ? Theme.of(context).colorScheme.surface
        : Colors.white;
  }

  Color mainTextColor(BuildContext context) {
    return isDarkMode(context)
        ? Theme.of(context).colorScheme.onSurface
        : AppColors.textPrimary;
  }

  Color secondaryTextColor(BuildContext context) {
    return isDarkMode(context)
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : Colors.grey.shade600;
  }

  Color accentColor(BuildContext context) {
    return isDarkMode(context)
        ? Theme.of(context).colorScheme.primary
        : AppColors.primary;
  }

  Color borderColor(BuildContext context) {
    return Theme.of(context).colorScheme.outlineVariant;
  }

  // -----------------------------------
  // FORMATAGE DES QUANTITÉS
  // -----------------------------------

  String formatQuantity(double quantity) {
    if (quantity == quantity.roundToDouble()) {
      return quantity.toInt().toString();
    }

    return quantity.toString();
  }

  // -----------------------------------
  // AFFICHER LES DÉTAILS D'UNE RECETTE
  // -----------------------------------

  void showRecipeDetails(
    BuildContext context,
    GeneratedRecipe recipe,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: backgroundColor(context),
      builder: (sheetContext) {
        final textColor = mainTextColor(sheetContext);
        final secondaryColor =
            secondaryTextColor(sheetContext);
        final primaryColor = accentColor(sheetContext);
        final surfaceColor = cardColor(sheetContext);

        return SafeArea(
          child: FractionallySizedBox(
            heightFactor: 0.85,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 650,
                ),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    22,
                    8,
                    22,
                    30,
                  ),
                  children: [
                    // -----------------------------------
                    // EN-TÊTE DE LA RECETTE
                    // -----------------------------------

                    Center(
                      child: Icon(
                        Icons.restaurant_menu,
                        size: 48,
                        color: primaryColor,
                      ),
                    ),

                    const SizedBox(height: 18),

                    Text(
                      recipe.name,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      recipe.description,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: secondaryColor,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 22),

                    // -----------------------------------
                    // INFORMATIONS DE LA RECETTE
                    // -----------------------------------

                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Chip(
                          avatar: const Icon(
                            Icons.timer_outlined,
                            size: 18,
                          ),
                          label: Text(
                            '${recipe.durationMinutes} min',
                          ),
                        ),

                        Chip(
                          avatar: const Icon(
                            Icons.star_outline,
                            size: 18,
                          ),
                          label: Text(
                            recipe.difficulty,
                          ),
                        ),

                        Chip(
                          label: Text(
                            recipe.category,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    // -----------------------------------
                    // INGRÉDIENTS NÉCESSAIRES
                    // -----------------------------------

                    Text(
                      'Ingrédients nécessaires',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Disponibilité indiquée par l’IA '
                      '(à vérifier avec votre frigo).',
                      style: TextStyle(
                        fontSize: 12,
                        color: secondaryColor,
                      ),
                    ),

                    const SizedBox(height: 12),

                    ...recipe.ingredients.map((ingredient) {
                      final statusColor = ingredient.available
                          ? primaryColor
                          : Colors.orange;

                      return Card(
                        color: surfaceColor,
                        margin: const EdgeInsets.only(
                          bottom: 10,
                        ),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: isDarkMode(sheetContext)
                              ? BorderSide(
                                  color: borderColor(sheetContext),
                                )
                              : BorderSide.none,
                        ),
                        child: ListTile(
                          leading: Icon(
                            ingredient.available
                                ? Icons.check_circle
                                : Icons.shopping_cart_outlined,
                            color: statusColor,
                          ),

                          title: Text(
                            ingredient.name,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: textColor,
                            ),
                          ),

                          subtitle: Text(
                            ingredient.available
                                ? 'Indiqué disponible'
                                : 'Ingrédient manquant',
                            style: TextStyle(
                              color: secondaryColor,
                              fontSize: 12,
                            ),
                          ),

                          trailing: Text(
                            '${formatQuantity(ingredient.quantity)} '
                            '${ingredient.unit}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                        ),
                      );
                    }),

                    const SizedBox(height: 24),

                    // -----------------------------------
                    // PRÉPARATION
                    // -----------------------------------

                    Text(
                      'Préparation',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),

                    const SizedBox(height: 16),

                    ...recipe.steps.asMap().entries.map(
                      (entry) {
                        final stepNumber = entry.key + 1;

                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: 18,
                          ),
                          child: Row(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: primaryColor,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '$stepNumber',
                                  style: TextStyle(
                                    color: Theme.of(sheetContext)
                                        .colorScheme
                                        .onPrimary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              const SizedBox(width: 14),

                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    top: 7,
                                  ),
                                  child: Text(
                                    entry.value,
                                    style: TextStyle(
                                      fontSize: 15,
                                      height: 1.5,
                                      color: textColor,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 20),

                    // -----------------------------------
                    // FERMER LES DÉTAILS
                    // -----------------------------------

                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(sheetContext);
                        },
                        child: const Text(
                          'Terminer',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // -----------------------------------
  // CARTE D'UNE RECETTE
  // -----------------------------------

  Widget buildRecipeCard(
    BuildContext context,
    GeneratedRecipe recipe,
    int index,
  ) {
    final textColor = mainTextColor(context);
    final secondaryColor = secondaryTextColor(context);
    final primaryColor = accentColor(context);

    return Card(
      color: cardColor(context),
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: isDarkMode(context)
            ? BorderSide(
                color: borderColor(context),
              )
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // -----------------------------------
            // EN-TÊTE CARTE
            // -----------------------------------

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(
                      alpha: 0.10,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.restaurant_menu,
                    size: 29,
                    color: primaryColor,
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        recipe.name,
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        recipe.category,
                        style: TextStyle(
                          color: primaryColor,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // -----------------------------------
            // DESCRIPTION
            // -----------------------------------

            Text(
              recipe.description,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: secondaryColor,
              ),
            ),

            const SizedBox(height: 16),

            // -----------------------------------
            // DURÉE, DIFFICULTÉ, INGRÉDIENTS
            // -----------------------------------

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(
                  avatar: const Icon(
                    Icons.schedule,
                    size: 17,
                  ),
                  label: Text(
                    '${recipe.durationMinutes} min',
                  ),
                ),

                Chip(
                  label: Text(
                    recipe.difficulty,
                  ),
                ),

                Chip(
                  label: Text(
                    '${recipe.ingredients.length} ingrédients',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // -----------------------------------
            // BOUTON VOIR LA RECETTE
            // -----------------------------------

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () {
                  showRecipeDetails(context, recipe);
                },
                icon: const Icon(
                  Icons.menu_book_outlined,
                ),
                label: const Text(
                  'Voir la recette',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -----------------------------------
  // INTERFACE PRINCIPALE
  // -----------------------------------

  @override
  Widget build(BuildContext context) {
    final textColor = mainTextColor(context);
    final secondaryColor = secondaryTextColor(context);
    final primaryColor = accentColor(context);

    return Scaffold(
      backgroundColor: backgroundColor(context),

      appBar: AppBar(
        title: Text(
          'Mes recettes IA',
          style: TextStyle(
            color: primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 650,
            ),
            child: recipes.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.restaurant_menu_outlined,
                          size: 64,
                          color: primaryColor,
                        ),

                        const SizedBox(height: 16),

                        Text(
                          'Aucune recette générée.',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'Ajoutez des ingrédients et '
                          'réessayez la génération IA.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: secondaryColor,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      // -----------------------------------
                      // EN-TÊTE
                      // -----------------------------------

                      Center(
                        child: Icon(
                          Icons.auto_awesome,
                          size: 50,
                          color: primaryColor,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        'Votre Chef IA a cuisiné pour vous !',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        '${recipes.length} recette(s) '
                        'générée(s) selon votre frigo',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          color: secondaryColor,
                        ),
                      ),

                      const SizedBox(height: 26),

                      // -----------------------------------
                      // LISTE DES RECETTES
                      // -----------------------------------

                      ...recipes.asMap().entries.map(
                        (entry) {
                          return buildRecipeCard(
                            context,
                            entry.value,
                            entry.key,
                          );
                        },
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
