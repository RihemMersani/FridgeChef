import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/animated_reveal.dart';
import '../../../l10n/app_localizations.dart';
import '../models/generated_recipe.dart';

class RecipeDetailsScreen extends StatelessWidget {
  final GeneratedRecipe recipe;

  const RecipeDetailsScreen({super.key, required this.recipe});

  String formatQuantity(double quantity) => quantity == quantity.roundToDouble()
      ? quantity.toInt().toString()
      : quantity.toString();

  String localizedUnit(String unit, double quantity, String languageCode) {
    if (unit != 'piece') return unit;
    switch (languageCode) {
      case 'en': return quantity == 1 ? 'piece' : 'pieces';
      case 'ar': return quantity == 1 ? 'قطعة' : 'قطع';
      default: return quantity == 1 ? 'pièce' : 'pièces';
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context)!;
    final t = Theme.of(context);
    final colors = t.colorScheme;
    final dark = t.brightness == Brightness.dark;
    final lang = Localizations.localeOf(context).languageCode;
    final accent = dark ? colors.primary : AppColors.primary;
    final fg = dark ? colors.onSurface : AppColors.textPrimary;
    final secondary = dark ? colors.onSurfaceVariant : Colors.grey.shade600;
    final surface = dark ? colors.surface : Colors.white;

    return Scaffold(
      backgroundColor: dark ? t.scaffoldBackgroundColor : AppColors.background,
      appBar: AppBar(title: Text(tr.viewRecipe, style: TextStyle(color: accent, fontWeight: FontWeight.bold))),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 32),
              children: [
                AnimatedReveal(
                  child: Column(
                    children: [
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(color: accent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(25)),
                        child: Icon(Icons.restaurant_menu, color: accent, size: 48),
                      ),
                      const SizedBox(height: 20),
                      Text(recipe.name, textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: fg)),
                      const SizedBox(height: 12),
                      Text(recipe.description, textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 15, color: secondary, height: 1.5)),
                      const SizedBox(height: 22),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Chip(avatar: const Icon(Icons.timer_outlined, size: 18), label: Text('${recipe.durationMinutes} min')),
                          Chip(avatar: const Icon(Icons.star_outline, size: 18), label: Text(recipe.difficulty)),
                          Chip(label: Text(recipe.category)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                AnimatedReveal(
                  index: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tr.requiredIngredients, style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: fg)),
                      const SizedBox(height: 8),
                      Text(tr.aiAvailabilityNotice, style: TextStyle(color: secondary, fontSize: 12)),
                      const SizedBox(height: 14),
                    ],
                  ),
                ),
                ...recipe.ingredients.asMap().entries.map((entry) {
                  final ingredient = entry.value;
                  return AnimatedReveal(
                    key: ValueKey('ingredient-${entry.key}-${ingredient.name}'),
                    index: entry.key + 2,
                    child: Card(
                      color: surface,
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: ListTile(
                        leading: Icon(
                          ingredient.available ? Icons.check_circle : Icons.shopping_cart_outlined,
                          color: ingredient.available ? accent : Colors.orange,
                        ),
                        title: Text(ingredient.name, style: TextStyle(fontWeight: FontWeight.w600, color: fg)),
                        subtitle: Text(ingredient.available ? tr.availableAi : tr.missingIngredient,
                            style: TextStyle(color: secondary)),
                        trailing: Text(
                          '${formatQuantity(ingredient.quantity)} ${localizedUnit(ingredient.unit, ingredient.quantity, lang)}',
                          style: TextStyle(fontWeight: FontWeight.bold, color: fg),
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 24),
                AnimatedReveal(
                  index: 2,
                  child: Text(tr.preparation, style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: fg)),
                ),
                const SizedBox(height: 18),
                ...recipe.steps.asMap().entries.map((entry) => AnimatedReveal(
                  key: ValueKey('step-${entry.key}'),
                  index: entry.key + 3,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                          child: Text('${entry.key + 1}',
                              style: TextStyle(color: colors.onPrimary, fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 7),
                            child: Text(entry.value, style: TextStyle(fontSize: 15, height: 1.5, color: fg)),
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
                const SizedBox(height: 20),
                AnimatedReveal(
                  index: 3,
                  child: SizedBox(
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.check_circle_outline),
                      label: Text(tr.finish, style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
