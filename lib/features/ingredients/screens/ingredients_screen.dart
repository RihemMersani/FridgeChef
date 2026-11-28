import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/animated_reveal.dart';
import '../../../core/utils/ingredient_translator.dart';
import '../../../l10n/app_localizations.dart';
import '../models/ingredient.dart';
import '../repositories/ingredient_repository.dart';

class IngredientsScreen extends StatefulWidget {
  const IngredientsScreen({super.key});

  @override
  State<IngredientsScreen> createState() => _IngredientsScreenState();
}

class _IngredientsScreenState extends State<IngredientsScreen> {
  final IngredientRepository repository = IngredientRepository();
  final TextEditingController searchController = TextEditingController();
  late final Stream<List<Ingredient>> ingredientsStream;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    ingredientsStream = repository.watchIngredients();
    debugPrint('FridgeChef catalogue : connecté = ${FirebaseAuth.instance.currentUser != null}');
    debugPrint('Firebase projectId : ${FirebaseFirestore.instance.app.options.projectId}');
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  String get languageCode => Localizations.localeOf(context).languageCode;

  String localizedText(String fr, String en, String ar) => switch (languageCode) {
    'en' => en,
    'ar' => ar,
    _ => fr,
  };

  String translatedName(Ingredient ingredient) =>
      IngredientTranslator.translate(ingredient.name, languageCode);

  String translatedCategory(String category) =>
      IngredientTranslator.translateCategory(category, languageCode);

  String categoryKey(String category) {
    var value = category.trim().toLowerCase();
    const replacements = <String, String>{
      'à': 'a', 'â': 'a', 'ä': 'a', 'é': 'e', 'è': 'e',
      'ê': 'e', 'ë': 'e', 'î': 'i', 'ï': 'i', 'ô': 'o',
      'ö': 'o', 'ù': 'u', 'û': 'u', 'ü': 'u', 'ç': 'c',
      'œ': 'oe',
    };
    replacements.forEach((from, to) => value = value.replaceAll(from, to));
    return value.replaceAll(RegExp(r'\s+'), ' ');
  }

  bool matchesSearch(Ingredient ingredient) {
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty) return true;
    return translatedName(ingredient).toLowerCase().contains(query) ||
        translatedCategory(ingredient.category).toLowerCase().contains(query) ||
        ingredient.name.toLowerCase().contains(query) ||
        ingredient.category.toLowerCase().contains(query);
  }

  IconData getIngredientIcon(String category) => switch (categoryKey(category)) {
    'legumes' => Icons.eco_outlined,
    'fruits' => Icons.apple_outlined,
    'produits laitiers' => Icons.egg_alt_outlined,
    'produits animaux' => Icons.egg_outlined,
    'viandes' => Icons.restaurant_outlined,
    'epices' => Icons.spa_outlined,
    _ => Icons.restaurant_outlined,
  };

  Widget buildIngredientCard(Ingredient ingredient) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final accent = dark ? colors.primary : AppColors.primary;
    final fg = dark ? colors.onSurface : AppColors.textPrimary;
    final secondary = colors.onSurfaceVariant;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark ? colors.surface : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: dark ? Border.all(color: colors.outlineVariant) : null,
      ),
      child: Row(
        children: [
          Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(getIngredientIcon(ingredient.category), color: accent, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(translatedName(ingredient),
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: fg)),
                const SizedBox(height: 5),
                Text(translatedCategory(ingredient.category),
                    style: TextStyle(fontSize: 13, color: secondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildTabContent(
    List<Ingredient> ingredients,
    Color primary,
    Color fg,
    Color secondary,
  ) {
    final filtered = ingredients.where(matchesSearch).toList();
    filtered.sort((a, b) => translatedName(a).toLowerCase()
        .compareTo(translatedName(b).toLowerCase()));

    if (filtered.isEmpty) {
      return AnimatedReveal(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.search_off_outlined, size: 60, color: primary),
              const SizedBox(height: 14),
              Text(localizedText('Aucun ingrédient trouvé.', 'No ingredients found.', 'لم يتم العثور على مكونات.'),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: fg)),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Text(
            localizedText('${filtered.length} ingrédient(s)',
                '${filtered.length} ingredient(s)', '${filtered.length} مكونات'),
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.bold, color: secondary),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            itemCount: filtered.length,
            itemBuilder: (context, index) => AnimatedReveal(
              key: ValueKey('catalog-${filtered[index].id}'),
              index: index,
              child: buildIngredientCard(filtered[index]),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final background = dark ? theme.scaffoldBackgroundColor : AppColors.background;
    final primary = dark ? colors.primary : AppColors.primary;
    final fg = dark ? colors.onSurface : AppColors.textPrimary;
    final secondary = colors.onSurfaceVariant;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(title: Text(l10n.ingredients,
          style: TextStyle(fontWeight: FontWeight.bold, color: primary))),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: StreamBuilder<List<Ingredient>>(
            stream: ingredientsStream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                final error = snapshot.error;
                final message = error is FirebaseException
                    ? 'Code : ${error.code}\nMessage : ${error.message}'
                    : error.toString();
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline, size: 48, color: Colors.red),
                        const SizedBox(height: 12),
                        Text(l10n.error, style: TextStyle(color: fg, fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        SelectableText(message, textAlign: TextAlign.center, style: TextStyle(color: secondary)),
                      ],
                    ),
                  ),
                );
              }
              if (!snapshot.hasData) {
                return Center(child: CircularProgressIndicator(color: primary));
              }

              final ingredients = snapshot.data!;
              final categoryNames = <String, String>{};
              for (final ingredient in ingredients) {
                final raw = ingredient.category.trim();
                if (raw.isNotEmpty) categoryNames.putIfAbsent(categoryKey(raw), () => raw);
              }
              final categories = categoryNames.keys.toList()
                ..sort((a, b) => translatedCategory(categoryNames[a]!)
                    .toLowerCase().compareTo(translatedCategory(categoryNames[b]!).toLowerCase()));
              final tabs = ['__all__', ...categories];

              return DefaultTabController(
                key: ValueKey(categories.join('|')),
                length: tabs.length,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: TextField(
                        controller: searchController,
                        textInputAction: TextInputAction.search,
                        onChanged: (value) => setState(() => searchQuery = value.toLowerCase().trim()),
                        decoration: InputDecoration(
                          hintText: l10n.searchIngredient,
                          hintStyle: TextStyle(color: secondary),
                          prefixIcon: Icon(Icons.search, color: primary),
                          suffixIcon: searchQuery.isNotEmpty
                              ? IconButton(
                                  tooltip: localizedText('Effacer la recherche', 'Clear search', 'مسح البحث'),
                                  icon: const Icon(Icons.clear),
                                  onPressed: () => setState(() {
                                    searchController.clear();
                                    searchQuery = '';
                                  }),
                                )
                              : null,
                          filled: true,
                          fillColor: dark ? colors.surface : Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: dark ? BorderSide(color: colors.outlineVariant) : BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: primary, width: 1.5),
                          ),
                        ),
                      ),
                    ),
                    Material(
                      color: background,
                      child: TabBar(
                        isScrollable: true,
                        tabAlignment: TabAlignment.start,
                        labelColor: primary,
                        unselectedLabelColor: secondary,
                        indicatorColor: primary,
                        indicatorSize: TabBarIndicatorSize.label,
                        dividerColor: colors.outlineVariant,
                        tabs: [
                          Tab(text: localizedText('Tous', 'All', 'الكل')),
                          ...categories.map((c) => Tab(text: translatedCategory(categoryNames[c]!))),
                        ],
                      ),
                    ),
                    Expanded(
                      child: TabBarView(
                        children: tabs.map((tab) {
                          final subset = tab == '__all__'
                              ? ingredients
                              : ingredients.where((item) => categoryKey(item.category) == tab).toList();
                          return buildTabContent(subset, primary, fg, secondary);
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
