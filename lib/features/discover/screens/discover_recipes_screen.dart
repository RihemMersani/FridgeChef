import 'package:flutter/material.dart';

import '../services/meal_api_service.dart';

class DiscoverRecipesScreen extends StatefulWidget {
  const DiscoverRecipesScreen({super.key});

  @override
  State<DiscoverRecipesScreen> createState() => _DiscoverRecipesScreenState();
}

class _DiscoverRecipesScreenState extends State<DiscoverRecipesScreen> {
  final MealApiService _api = MealApiService();
  final TextEditingController _searchController =
      TextEditingController(text: 'chicken');

  late Future<List<ExternalMeal>> _recipesFuture;
  String _currentSearch = 'chicken';

  String tr(String fr, String en, String ar) {
    final lang = Localizations.localeOf(context).languageCode;
    return lang == 'en' ? en : lang == 'ar' ? ar : fr;
  }

  @override
  void initState() {
    super.initState();
    _recipesFuture = _api.searchMeals(_currentSearch);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _search() {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _currentSearch = query;
      _recipesFuture = _api.searchMeals(query);
    });
  }

  void _retry() {
    setState(() => _recipesFuture = _api.searchMeals(_currentSearch));
  }

  void _openRecipe(ExternalMeal meal) {
    // Navigator.of(context) résout le Navigator IMBRIQUÉ de DiscoverNestedTab.
    // Le BottomNavigationBar de HomeScreen reste à l'écran.
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ExternalRecipeDetailsScreen(meal: meal),
      ),
    );
  }

  Widget _buildRecipeCard(ExternalMeal meal) {
    final theme = Theme.of(context);
    final subtitle = [meal.category, meal.area]
        .where((value) => value.isNotEmpty)
        .join(' • ');

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(
        onTap: () => _openRecipe(meal),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 104,
                  height: 104,
                  child: meal.imageUrl.isEmpty
                      ? const Icon(Icons.restaurant, size: 40)
                      : Image.network(
                          meal.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.restaurant, size: 40),
                        ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meal.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      tr('Voir la recette', 'View recipe', 'عرض الوصفة'),
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: theme.colorScheme.primary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResults() {
    return FutureBuilder<List<ExternalMeal>>(
      future: _recipesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(48),
              child: CircularProgressIndicator(),
            ),
          );
        }
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.wifi_off_rounded, size: 52),
                  const SizedBox(height: 14),
                  Text(
                    tr('Impossible de charger les recettes.',
                        'Unable to load recipes.', 'تعذر تحميل الوصفات.'),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${snapshot.error}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _retry,
                    icon: const Icon(Icons.refresh),
                    label: Text(tr('Réessayer', 'Retry', 'إعادة المحاولة')),
                  ),
                ],
              ),
            ),
          );
        }
        final meals = snapshot.data ?? [];
        if (meals.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                tr('Aucune recette trouvée. Essaie un nom en anglais.',
                    'No recipes found. Try another name.',
                    'لم يتم العثور على وصفات. جرب اسماً آخر بالإنجليزية.'),
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: meals.length,
          itemBuilder: (context, index) => _buildRecipeCard(meals[index]),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          tr('Découvrir des recettes', 'Discover recipes', 'اكتشف وصفات'),
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.travel_explore_rounded,
                          size: 38, color: theme.colorScheme.primary),
                      const SizedBox(height: 12),
                      Text(
                        tr('Explore de nouvelles recettes',
                            'Explore new recipes', 'استكشف وصفات جديدة'),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(tr(
                        'Recherche des plats du monde entier grâce à notre catalogue externe.',
                        'Search meals from around the world using our external catalogue.',
                        'ابحث عن أطباق من جميع أنحاء العالم.',
                      )),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _search(),
                  decoration: InputDecoration(
                    labelText: tr('Nom du plat (en anglais)',
                        'Meal name', 'اسم الطبق بالإنجليزية'),
                    hintText: 'chicken, pasta, beef...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      tooltip: tr('Rechercher', 'Search', 'بحث'),
                      onPressed: _search,
                      icon: const Icon(Icons.arrow_forward),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _search,
                  icon: const Icon(Icons.search),
                  label: Text(tr('Rechercher des recettes',
                      'Search recipes', 'البحث عن وصفات')),
                ),
                const SizedBox(height: 25),
                Text(
                  tr('Résultats', 'Results', 'النتائج'),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _buildResults(),
                const SizedBox(height: 14),
                Text(
                  tr('Recettes fournies par TheMealDB.',
                      'Recipes provided by TheMealDB.',
                      'الوصفات مقدمة من TheMealDB.'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Écran de détail poussé SUR la pile de navigation de l'onglet Découvrir.
class ExternalRecipeDetailsScreen extends StatelessWidget {
  const ExternalRecipeDetailsScreen({super.key, required this.meal});

  final ExternalMeal meal;

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    String tr(String fr, String en, String ar) =>
        lang == 'en' ? en : lang == 'ar' ? ar : fr;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(meal.name, overflow: TextOverflow.ellipsis)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (meal.imageUrl.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.network(
                      meal.imageUrl,
                      height: 240,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const SizedBox(
                        height: 180,
                        child: Icon(Icons.restaurant, size: 64),
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                Text(
                  meal.name,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  if (meal.category.isNotEmpty) Chip(label: Text(meal.category)),
                  if (meal.area.isNotEmpty) Chip(label: Text(meal.area)),
                ]),
                const SizedBox(height: 20),
                Text(tr('Ingrédients', 'Ingredients', 'المكونات'),
                    style: theme.textTheme.titleLarge),
                const SizedBox(height: 10),
                ...meal.ingredients.map((ingredient) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.check_circle_outline,
                              size: 18, color: theme.colorScheme.primary),
                          const SizedBox(width: 10),
                          Expanded(child: Text(ingredient)),
                        ],
                      ),
                    )),
                const SizedBox(height: 20),
                Text(tr('Préparation', 'Instructions', 'طريقة التحضير'),
                    style: theme.textTheme.titleLarge),
                const SizedBox(height: 10),
                SelectableText(
                  meal.instructions.isEmpty
                      ? tr('Instructions indisponibles.',
                          'Instructions unavailable.', 'التعليمات غير متوفرة.')
                      : meal.instructions,
                  style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
