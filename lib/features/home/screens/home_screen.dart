
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/providers/app_provider.dart';
import '../../../l10n/app_localizations.dart';

import '../../ingredients/screens/ingredients_screen.dart';
import '../../ingredients/repositories/ingredient_repository.dart';

import '../../fridge/screens/my_fridge_screen.dart';
import '../../fridge/repositories/fridge_repository.dart';

import '../../recipes/services/recipe_ai_service.dart';
import '../../recipes/models/generated_recipe.dart';
import '../../recipes/screens/generated_recipes_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FridgeRepository fridgeRepository =
      FridgeRepository();

  final IngredientRepository ingredientRepository =
      IngredientRepository();

  final RecipeAIService recipeAIService =
      RecipeAIService();

  // =====================================
  // NAVIGATION
  // =====================================

  // 0 = Accueil
  // 1 = Mon Frigo
  // 2 = Ingrédients
  int selectedIndex = 0;

  bool isGenerating = false;

  void selectTab(int index) {
    if (index < 0 || index > 2) return;

    if (selectedIndex != index) {
      setState(() {
        selectedIndex = index;
      });
    }
  }

  void selectTabFromDrawer(int index) {
    // Fermer le Drawer avant de changer d'onglet.
    Navigator.pop(context);
    selectTab(index);
  }

  // =====================================
  // TRADUCTIONS
  // =====================================

  String localizedText(
    String languageCode, {
    required String fr,
    required String en,
    required String ar,
  }) {
    switch (languageCode) {
      case 'en':
        return en;
      case 'ar':
        return ar;
      default:
        return fr;
    }
  }

  Future<void> changeAppLanguage(
    String languageCode,
  ) async {
    await context
        .read<AppProvider>()
        .changeLanguage(languageCode);
  }

  // =====================================
  // DÉCONNEXION
  // =====================================

  Future<void> logout() async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      if (!mounted) return;

      final languageCode =
          context.read<AppProvider>().languageCode;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            localizedText(
              languageCode,
              fr: 'Impossible de se déconnecter.',
              en: 'Unable to sign out.',
              ar: 'تعذر تسجيل الخروج.',
            ),
          ),
        ),
      );
    }
  }

  // =====================================
  // QUANTITÉS
  // =====================================

  String formatQuantity(double quantity) {
    return quantity == quantity.roundToDouble()
        ? quantity.toInt().toString()
        : quantity.toString();
  }

  // =====================================
  // GÉNÉRATION GEMINI MULTILINGUE
  // =====================================

  Future<void> generateRecipesWithAI() async {
    if (isGenerating) return;

    final selectedLanguage =
        context.read<AppProvider>().languageCode;

    setState(() {
      isGenerating = true;
    });

    try {
      // 1. Lire le frigo.
      final fridgeItems =
          await fridgeRepository.getFridgeItems();

      if (!mounted) return;

      if (fridgeItems.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              localizedText(
                selectedLanguage,
                fr: 'Votre frigo est vide ! '
                    'Ajoutez des ingrédients.',
                en: 'Your fridge is empty! '
                    'Add some ingredients.',
                ar: 'ثلاجتك فارغة! أضف بعض المكونات.',
              ),
            ),
          ),
        );

        return;
      }

      // 2. Lire les noms dans le catalogue.
      final ingredients =
          await ingredientRepository.getIngredients();

      final ingredientNames = {
        for (final ingredient in ingredients)
          ingredient.id: ingredient.name,
      };

      // 3. Construire la liste pour Gemini.
      final availableIngredients =
          fridgeItems.map((item) {
        final name =
            ingredientNames[item.ingredientId] ??
                item.ingredientId;

        return '$name : '
            '${formatQuantity(item.quantity)} '
            '${item.unit}';
      }).toList();

      debugPrint(
        'FridgeChef : '
        '${availableIngredients.length} '
        'ingrédients envoyés à Gemini.',
      );

      debugPrint(
        'FridgeChef : langue Gemini = '
        '$selectedLanguage',
      );

      // 4. Génération multilingue.
      final jsonResponse =
          await recipeAIService.generateRecipes(
        availableIngredients,
        languageCode: selectedLanguage,
      );

      // 5. Parser les recettes.
      final generatedRecipes =
          GeneratedRecipe.fromGeminiResponse(
        jsonResponse,
      );

      if (!mounted) return;

      // 6. Ouvrir les résultats.
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => GeneratedRecipesScreen(
            recipes: generatedRecipes,
          ),
        ),
      );
    } catch (e) {
      debugPrint(
        'Erreur FridgeChef AI : $e',
      );

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: Text(
              localizedText(
                selectedLanguage,
                fr: 'Erreur Gemini AI',
                en: 'Gemini AI error',
                ar: 'خطأ في Gemini AI',
              ),
            ),
            content: SingleChildScrollView(
              child: SelectableText(
                e.toString(),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: Text(
                  localizedText(
                    selectedLanguage,
                    fr: 'Fermer',
                    en: 'Close',
                    ar: 'إغلاق',
                  ),
                ),
              ),
            ],
          );
        },
      );
    } finally {
      if (mounted) {
        setState(() {
          isGenerating = false;
        });
      }
    }
  }

  // =====================================
  // DRAWER MULTILINGUE
  // =====================================

  Widget buildDrawer(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<AppProvider>();

    final languageCode = provider.languageCode;
    final isDarkMode = provider.isDarkMode;

    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final accent = isDarkMode
        ? colors.primary
        : AppColors.primary;

    final user = FirebaseAuth.instance.currentUser;

    final displayName =
        user?.displayName?.trim().isNotEmpty == true
            ? user!.displayName!.trim()
            : 'Chef';

    final email = user?.email ?? '';

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            // =================================
            // EN-TÊTE
            // =================================

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              color: accent.withValues(alpha: 0.10),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.restaurant_menu,
                    size: 52,
                    color: accent,
                  ),

                  const SizedBox(height: 12),

                  Text(
                    l10n.appName,
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: accent,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    displayName,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: colors.onSurface,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    email,
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // =================================
            // LIENS DE NAVIGATION
            // =================================

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                ),
                children: [
                  ListTile(
                    leading: Icon(
                      Icons.home_outlined,
                      color: accent,
                    ),
                    title: Text(
                      localizedText(
                        languageCode,
                        fr: 'Accueil',
                        en: 'Home',
                        ar: 'الرئيسية',
                      ),
                    ),
                    selected: selectedIndex == 0,
                    selectedColor: accent,
                    onTap: () => selectTabFromDrawer(0),
                  ),

                  ListTile(
                    leading: Icon(
                      Icons.kitchen_outlined,
                      color: accent,
                    ),
                    title: Text(l10n.myFridge),
                    selected: selectedIndex == 1,
                    selectedColor: accent,
                    onTap: () => selectTabFromDrawer(1),
                  ),

                  ListTile(
                    leading: Icon(
                      Icons.list_alt_outlined,
                      color: accent,
                    ),
                    title: Text(l10n.ingredients),
                    selected: selectedIndex == 2,
                    selectedColor: accent,
                    onTap: () => selectTabFromDrawer(2),
                  ),

                  const Divider(),

                  // =================================
                  // PARAMÈTRES
                  // =================================

                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      16,
                      12,
                      16,
                      8,
                    ),
                    child: Text(
                      l10n.settings,
                      style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  ListTile(
                    leading: Icon(
                      Icons.language_outlined,
                      color: accent,
                    ),
                    title: Text(l10n.language),
                    subtitle: Text(
                      languageCode == 'fr'
                          ? 'Français'
                          : languageCode == 'en'
                              ? 'English'
                              : 'العربية',
                    ),
                    trailing: PopupMenuButton<String>(
                      tooltip: l10n.language,
                      icon: const Icon(
                        Icons.arrow_drop_down,
                      ),
                      initialValue: languageCode,
                      onSelected: changeAppLanguage,
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: 'fr',
                          child: Text('🇫🇷 Français'),
                        ),
                        PopupMenuItem(
                          value: 'en',
                          child: Text('🇬🇧 English'),
                        ),
                        PopupMenuItem(
                          value: 'ar',
                          child: Text('🇹🇳 العربية'),
                        ),
                      ],
                    ),
                  ),

                  SwitchListTile(
                    secondary: Icon(
                      isDarkMode
                          ? Icons.dark_mode_outlined
                          : Icons.light_mode_outlined,
                      color: accent,
                    ),
                    title: Text(
                      isDarkMode
                          ? l10n.darkMode
                          : l10n.lightMode,
                    ),
                    value: isDarkMode,
                    activeThumbColor: accent,
                    onChanged: (_) {
                      context
                          .read<AppProvider>()
                          .toggleTheme();
                    },
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // =================================
            // DÉCONNEXION
            // =================================

            ListTile(
              leading: const Icon(
                Icons.logout,
                color: Colors.red,
              ),
              title: Text(
                l10n.logout,
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
              enabled: !isGenerating,
              onTap: () {
                Navigator.pop(context);
                logout();
              },
            ),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  // =====================================
  // APP BAR DE L'ACCUEIL
  // =====================================

  PreferredSizeWidget buildHomeAppBar(
    AppLocalizations l10n,
    AppProvider provider,
    Color accent,
  ) {
    final languageCode = provider.languageCode;
    final isDarkMode = provider.isDarkMode;

    return AppBar(
      title: Text(
        l10n.appName,
        style: TextStyle(
          color: accent,
          fontWeight: FontWeight.bold,
        ),
      ),

      actions: [
        // Langue
        PopupMenuButton<String>(
          tooltip: l10n.language,
          icon: Icon(
            Icons.language_outlined,
            color: accent,
          ),
          initialValue: languageCode,
          onSelected: changeAppLanguage,
          itemBuilder: (_) => const [
            PopupMenuItem(
              value: 'fr',
              child: Text('🇫🇷 Français'),
            ),
            PopupMenuItem(
              value: 'en',
              child: Text('🇬🇧 English'),
            ),
            PopupMenuItem(
              value: 'ar',
              child: Text('🇹🇳 العربية'),
            ),
          ],
        ),

        // Thème
        IconButton(
          tooltip: isDarkMode
              ? l10n.lightMode
              : l10n.darkMode,
          onPressed: () {
            context
                .read<AppProvider>()
                .toggleTheme();
          },
          icon: Icon(
            isDarkMode
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined,
            color: accent,
          ),
        ),

        // Déconnexion
        IconButton(
          tooltip: l10n.logout,
          onPressed: isGenerating ? null : logout,
          icon: Icon(
            Icons.logout,
            color: accent,
          ),
        ),
      ],
    );
  }

  // =====================================
  // CORPS DE L'ACCUEIL
  // =====================================

  Widget buildHomeBody(
    AppLocalizations l10n,
    Color cardColor,
    Color mainTextColor,
    Color secondaryTextColor,
    Color accentColor,
  ) {
    final user = FirebaseAuth.instance.currentUser;

    final name =
        user?.displayName?.trim().isNotEmpty == true
            ? user!.displayName!.trim()
            : 'Chef';

    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 450,
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.stretch,
              children: [
                // =================================
                // BIENVENUE
                // =================================

                Icon(
                  Icons.restaurant_menu,
                  size: 75,
                  color: accentColor,
                ),

                const SizedBox(height: 20),

                Text(
                  l10n.welcomeChef(name),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: mainTextColor,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  l10n.homeSubtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: secondaryTextColor,
                  ),
                ),

                const SizedBox(height: 30),

                // =================================
                // CARTE MON FRIGO
                // =================================

                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius:
                        BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.kitchen_outlined,
                        color: accentColor,
                        size: 50,
                      ),

                      const SizedBox(height: 14),

                      Text(
                        l10n.myFridge,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: mainTextColor,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        l10n.fridgeDescription,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          color: secondaryTextColor,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Mon Frigo : changement d'onglet.
                SizedBox(
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed: isGenerating
                        ? null
                        : () => selectTab(1),
                    icon: const Icon(
                      Icons.kitchen_outlined,
                    ),
                    label: Text(
                      l10n.openFridge,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // Catalogue : changement d'onglet.
                SizedBox(
                  height: 55,
                  child: OutlinedButton.icon(
                    onPressed: isGenerating
                        ? null
                        : () => selectTab(2),
                    icon: const Icon(
                      Icons.list_alt_outlined,
                    ),
                    label: Text(l10n.viewIngredients),
                  ),
                ),

                const SizedBox(height: 24),

                // =================================
                // CARTE CHEF IA
                // =================================

                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius:
                        BorderRadius.circular(20),
                    border: Border.all(
                      color: accentColor.withValues(
                        alpha: 0.15,
                      ),
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.auto_awesome,
                        color: accentColor,
                        size: 42,
                      ),

                      const SizedBox(height: 12),

                      Text(
                        l10n.aiChef,
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: mainTextColor,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        l10n.aiDescription,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: secondaryTextColor,
                          fontSize: 14,
                        ),
                      ),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton.icon(
                          onPressed: isGenerating
                              ? null
                              : generateRecipesWithAI,
                          icon: isGenerating
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child:
                                      CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.auto_awesome,
                                ),
                          label: Text(
                            isGenerating
                                ? l10n.generating
                                : l10n.generateRecipes,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =====================================
  // BOTTOM NAVIGATION BAR
  // =====================================

  Widget buildBottomNavigationBar(
    AppLocalizations l10n,
    AppProvider provider,
    Color accent,
  ) {
    final languageCode = provider.languageCode;
    final dark = provider.isDarkMode;

    return BottomNavigationBar(
      currentIndex: selectedIndex,
      onTap: selectTab,
      type: BottomNavigationBarType.fixed,

      backgroundColor: dark
          ? Theme.of(context).colorScheme.surface
          : Colors.white,

      selectedItemColor: accent,

      unselectedItemColor:
          Theme.of(context).colorScheme.onSurfaceVariant,

      selectedFontSize: 12,
      unselectedFontSize: 11,

      showSelectedLabels: true,
      showUnselectedLabels: true,

      items: [
        BottomNavigationBarItem(
          icon: const Icon(Icons.home_outlined),
          activeIcon: const Icon(Icons.home),
          label: localizedText(
            languageCode,
            fr: 'Accueil',
            en: 'Home',
            ar: 'الرئيسية',
          ),
        ),

        BottomNavigationBarItem(
          icon: const Icon(Icons.kitchen_outlined),
          activeIcon: const Icon(Icons.kitchen),
          label: l10n.myFridge,
        ),

        BottomNavigationBarItem(
          icon: const Icon(Icons.list_alt_outlined),
          activeIcon: const Icon(Icons.list_alt),
          label: l10n.ingredients,
        ),
      ],
    );
  }

  // =====================================
  // INTERFACE PRINCIPALE
  // =====================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final appProvider = context.watch<AppProvider>();
    final isDarkMode = appProvider.isDarkMode;

    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final backgroundColor = isDarkMode
        ? theme.scaffoldBackgroundColor
        : AppColors.background;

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

    return Scaffold(
      backgroundColor: backgroundColor,

      // Le Drawer reste sur l'accueil.
      drawer: selectedIndex == 0
          ? buildDrawer(context)
          : null,

      // Les écrans Mon Frigo et Ingrédients
      // possèdent déjà leurs propres AppBar.
      appBar: selectedIndex == 0
          ? buildHomeAppBar(
              l10n,
              appProvider,
              accentColor,
            )
          : null,

      // IndexedStack conserve les écrans
      // montés lorsqu'on change d'onglet.
      body: IndexedStack(
        index: selectedIndex,
        children: [
          buildHomeBody(
            l10n,
            cardColor,
            mainTextColor,
            secondaryTextColor,
            accentColor,
          ),

          const MyFridgeScreen(),

          const IngredientsScreen(),
        ],
      ),

      // Barre de navigation persistante.
      bottomNavigationBar: buildBottomNavigationBar(
        l10n,
        appProvider,
        accentColor,
      ),
    );
  }
}
