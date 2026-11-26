import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../models/generated_recipe.dart';

class GeneratedRecipesScreen extends StatelessWidget {
  final List<GeneratedRecipe> recipes;
  const GeneratedRecipesScreen({super.key, required this.recipes});

  String formatQuantity(double n) => n == n.roundToDouble() ? '${n.toInt()}' : '$n';

  void showRecipeDetails(BuildContext context, GeneratedRecipe recipe) {
    showModalBottomSheet<void>(
      context: context, isScrollControlled: true, showDragHandle: true,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? Theme.of(context).scaffoldBackgroundColor : AppColors.background,
      builder: (sheetContext) {
        final tr = AppLocalizations.of(sheetContext)!;
        final t = Theme.of(sheetContext);
        final dark = t.brightness == Brightness.dark;
        final accent = dark ? t.colorScheme.primary : AppColors.primary;
        final fg = dark ? t.colorScheme.onSurface : AppColors.textPrimary;
        final secondary = dark ? t.colorScheme.onSurfaceVariant : Colors.grey.shade600;
        final surface = dark ? t.colorScheme.surface : Colors.white;
        return SafeArea(child: FractionallySizedBox(heightFactor: 0.85,
          child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 650),
            child: ListView(padding: const EdgeInsets.fromLTRB(22, 8, 22, 30), children: [
              Center(child: Icon(Icons.restaurant_menu, size: 48, color: accent)),
              const SizedBox(height: 18),
              Text(recipe.name, textAlign: TextAlign.center,
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: fg)),
              const SizedBox(height: 12),
              Text(recipe.description, textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: secondary)),
              const SizedBox(height: 22),
              Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
                Chip(avatar: const Icon(Icons.timer_outlined, size: 18),
                  label: Text('${recipe.durationMinutes} min')),
                Chip(avatar: const Icon(Icons.star_outline, size: 18),
                  label: Text(recipe.difficulty)),
                Chip(label: Text(recipe.category)),
              ]),
              const SizedBox(height: 28),
              Text(tr.requiredIngredients, style: TextStyle(fontSize: 21,
                fontWeight: FontWeight.bold, color: fg)),
              const SizedBox(height: 8),
              Text(tr.aiAvailabilityNotice, style: TextStyle(color: secondary, fontSize: 12)),
              const SizedBox(height: 12),
              ...recipe.ingredients.map((ingredient) => Card(
                color: surface, elevation: 0,
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: Icon(ingredient.available ? Icons.check_circle : Icons.shopping_cart_outlined,
                    color: ingredient.available ? accent : Colors.orange),
                  title: Text(ingredient.name, style: TextStyle(fontWeight: FontWeight.w600, color: fg)),
                  subtitle: Text(ingredient.available ? tr.availableAi : tr.missingIngredient,
                    style: TextStyle(color: secondary)),
                  trailing: Text('${formatQuantity(ingredient.quantity)} ${ingredient.unit}',
                    style: TextStyle(fontWeight: FontWeight.bold, color: fg)),
                ))),
              const SizedBox(height: 24),
              Text(tr.preparation, style: TextStyle(fontSize: 21,
                fontWeight: FontWeight.bold, color: fg)),
              const SizedBox(height: 16),
              ...recipe.steps.asMap().entries.map((entry) => Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(width: 36, height: 36, alignment: Alignment.center,
                    decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                    child: Text('${entry.key + 1}', style: TextStyle(
                      color: t.colorScheme.onPrimary, fontWeight: FontWeight.bold))),
                  const SizedBox(width: 14),
                  Expanded(child: Padding(padding: const EdgeInsets.only(top: 7),
                    child: Text(entry.value, style: TextStyle(fontSize: 15, height: 1.5, color: fg)))),
                ]))),
              const SizedBox(height: 20),
              SizedBox(height: 52, child: ElevatedButton(
                onPressed: () => Navigator.pop(sheetContext),
                child: Text(tr.finish, style: const TextStyle(fontWeight: FontWeight.bold)))),
            ])))));
      });
  }

  Widget buildRecipeCard(BuildContext context, GeneratedRecipe recipe) {
    final tr = AppLocalizations.of(context)!;
    final t = Theme.of(context);
    final dark = t.brightness == Brightness.dark;
    final accent = dark ? t.colorScheme.primary : AppColors.primary;
    final fg = dark ? t.colorScheme.onSurface : AppColors.textPrimary;
    final secondary = dark ? t.colorScheme.onSurfaceVariant : Colors.grey.shade600;
    return Card(
      color: dark ? t.colorScheme.surface : Colors.white,
      elevation: 0, margin: const EdgeInsets.only(bottom: 18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22),
        side: dark ? BorderSide(color: t.colorScheme.outlineVariant) : BorderSide.none),
      child: Padding(padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: 56, height: 56,
              decoration: BoxDecoration(color: accent.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(16)),
              child: Icon(Icons.restaurant_menu, color: accent, size: 29)),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(recipe.name, style: TextStyle(fontSize: 19,
                fontWeight: FontWeight.bold, color: fg)),
              const SizedBox(height: 6),
              Text(recipe.category, style: TextStyle(color: accent, fontSize: 13)),
            ])),
          ]),
          const SizedBox(height: 16),
          Text(recipe.description, style: TextStyle(color: secondary, fontSize: 14, height: 1.5)),
          const SizedBox(height: 16),
          Wrap(spacing: 8, runSpacing: 8, children: [
            Chip(avatar: const Icon(Icons.schedule, size: 17),
              label: Text('${recipe.durationMinutes} min')),
            Chip(label: Text(recipe.difficulty)),
            Chip(label: Text(tr.recipeIngredientCount(recipe.ingredients.length))),
          ]),
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, height: 50,
            child: ElevatedButton.icon(onPressed: () => showRecipeDetails(context, recipe),
              icon: const Icon(Icons.menu_book_outlined),
              label: Text(tr.viewRecipe, style: const TextStyle(fontWeight: FontWeight.bold)))),
        ])));
  }

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context)!;
    final t = Theme.of(context);
    final dark = t.brightness == Brightness.dark;
    final accent = dark ? t.colorScheme.primary : AppColors.primary;
    final fg = dark ? t.colorScheme.onSurface : AppColors.textPrimary;
    final secondary = dark ? t.colorScheme.onSurfaceVariant : Colors.grey.shade600;
    return Scaffold(
      backgroundColor: dark ? t.scaffoldBackgroundColor : AppColors.background,
      appBar: AppBar(title: Text(tr.aiRecipes,
        style: TextStyle(color: accent, fontWeight: FontWeight.bold))),
      body: SafeArea(child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 650),
        child: recipes.isEmpty
          ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.restaurant_menu_outlined, size: 64, color: accent),
              const SizedBox(height: 16),
              Text(tr.noRecipes, style: TextStyle(fontSize: 18, color: fg)),
              const SizedBox(height: 8),
              Text(tr.noRecipesHint, style: TextStyle(color: secondary)),
            ]))
          : ListView(padding: const EdgeInsets.all(20), children: [
              Center(child: Icon(Icons.auto_awesome, size: 50, color: accent)),
              const SizedBox(height: 12),
              Text(tr.aiResultTitle, textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: fg)),
              const SizedBox(height: 10),
              Text(tr.recipeCount(recipes.length), textAlign: TextAlign.center,
                style: TextStyle(color: secondary, fontSize: 15)),
              const SizedBox(height: 26),
              ...recipes.map((r) => buildRecipeCard(context, r)),
            ])))));
  }
}
