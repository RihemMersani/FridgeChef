import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/animated_reveal.dart';
import '../../../l10n/app_localizations.dart';
import '../models/generated_recipe.dart';

class GeneratedRecipesScreen extends StatelessWidget {
  final List<GeneratedRecipe> recipes;

  const GeneratedRecipesScreen({
    super.key,
    required this.recipes,
  });

  void openRecipeDetails(BuildContext context, GeneratedRecipe recipe) {
    Navigator.pushNamed(context, '/recipe-details', arguments: recipe);
  }

  Widget buildRecipeCard(BuildContext context, GeneratedRecipe recipe, int index) {
    final tr = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final colors = theme.colorScheme;
    final accent = dark ? colors.primary : AppColors.primary;
    final fg = dark ? colors.onSurface : AppColors.textPrimary;
    final secondary = dark ? colors.onSurfaceVariant : Colors.grey.shade600;

    return AnimatedReveal(
      key: ValueKey('recipe-$index-${recipe.name}'),
      index: index,
      child: Card(
        color: dark ? colors.surface : Colors.white,
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: dark ? BorderSide(color: colors.outlineVariant) : BorderSide.none,
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(Icons.restaurant_menu, color: accent, size: 29),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(recipe.name, style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: fg)),
                        const SizedBox(height: 6),
                        Text(recipe.category, style: TextStyle(color: accent, fontSize: 13)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(recipe.description, style: TextStyle(color: secondary, fontSize: 14, height: 1.5)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(avatar: const Icon(Icons.schedule, size: 17), label: Text('${recipe.durationMinutes} min')),
                  Chip(label: Text(recipe.difficulty)),
                  Chip(label: Text(tr.recipeIngredientCount(recipe.ingredients.length))),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () => openRecipeDetails(context, recipe),
                  icon: const Icon(Icons.menu_book_outlined),
                  label: Text(tr.viewRecipe, style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context)!;
    final t = Theme.of(context);
    final dark = t.brightness == Brightness.dark;
    final colors = t.colorScheme;
    final accent = dark ? colors.primary : AppColors.primary;
    final fg = dark ? colors.onSurface : AppColors.textPrimary;
    final secondary = dark ? colors.onSurfaceVariant : Colors.grey.shade600;

    return Scaffold(
      backgroundColor: dark ? t.scaffoldBackgroundColor : AppColors.background,
      appBar: AppBar(title: Text(tr.aiRecipes, style: TextStyle(color: accent, fontWeight: FontWeight.bold))),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: recipes.isEmpty
                ? Center(
                    child: AnimatedReveal(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.restaurant_menu_outlined, size: 64, color: accent),
                          const SizedBox(height: 16),
                          Text(tr.noRecipes, style: TextStyle(fontSize: 18, color: fg)),
                          const SizedBox(height: 8),
                          Text(tr.noRecipesHint, textAlign: TextAlign.center, style: TextStyle(color: secondary)),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: recipes.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return AnimatedReveal(
                          child: Column(
                            children: [
                              Icon(Icons.auto_awesome, size: 50, color: accent),
                              const SizedBox(height: 12),
                              Text(tr.aiResultTitle, textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: fg)),
                              const SizedBox(height: 10),
                              Text(tr.recipeCount(recipes.length), textAlign: TextAlign.center,
                                  style: TextStyle(color: secondary, fontSize: 15)),
                              const SizedBox(height: 26),
                            ],
                          ),
                        );
                      }
                      return buildRecipeCard(context, recipes[index - 1], index);
                    },
                  ),
          ),
        ),
      ),
    );
  }
}
