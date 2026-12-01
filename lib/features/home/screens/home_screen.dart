import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_page_transitions.dart';
import '../../../core/providers/app_provider.dart';
import '../../../l10n/app_localizations.dart';

import '../../ingredients/screens/ingredients_screen.dart';
import '../../ingredients/repositories/ingredient_repository.dart';
import '../../fridge/screens/my_fridge_screen.dart';
import '../../fridge/repositories/fridge_repository.dart';
import '../../recipes/services/recipe_ai_service.dart';
import '../../recipes/models/generated_recipe.dart';
import '../../recipes/screens/generated_recipes_screen.dart';
import '../../settings/screens/settings_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../../about/screens/about_screen.dart';
import '../../discover/screens/discover_nested_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  // Animation légère : fondu + glissement vertical, échelonnés.
  Widget _reveal({
    required Widget child,
    required double start,
    required double end,
  }) {
    final progress = CurvedAnimation(
      parent: _entranceController,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: progress,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.10),
          end: Offset.zero,
        ).animate(progress),
        child: child,
      ),
    );
  }

  final FridgeRepository fridgeRepository = FridgeRepository();
  final IngredientRepository ingredientRepository = IngredientRepository();
  final RecipeAIService recipeAIService = RecipeAIService();

  int selectedIndex = 0;
  bool isGenerating = false;

  String localizedText(String languageCode, {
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

  String formatQuantity(double quantity) =>
      quantity == quantity.roundToDouble()
          ? quantity.toInt().toString()
          : quantity.toString();

  void selectTab(int index) {
    if (index < 0 || index > 3 || selectedIndex == index) return;
    setState(() => selectedIndex = index);
  }

  void selectTabFromDrawer(int index) {
    Navigator.pop(context);
    selectTab(index);
  }

  void openSettingsFromDrawer() {
    // The Drawer is a route on the navigator. Close it before pushing.
    Navigator.pop(context);
    Navigator.push<void>(
      context,
      AppPageTransitions.fadeSlide<void>(const SettingsScreen()),
    );
  }

  Future<void> openProfileFromDrawer() async {
    Navigator.pop(context);
    await Navigator.push<void>(
      context,
      AppPageTransitions.fadeSlide<void>(const ProfileScreen()),
    );
    // Refresh the displayed Firebase name when returning from the profile.
    if (mounted) setState(() {});
  }

  void openAboutFromDrawer() {
    Navigator.pop(context);
    Navigator.push<void>(
      context,
      AppPageTransitions.fadeSlide<void>(const AboutScreen()),
    );
  }

  void openDiscoverFromDrawer() {
    Navigator.pop(context);
    selectTab(3);
  }

  void openNotifications() {
    Navigator.pushNamed(context, '/notifications');
  }

  void openNotificationsFromDrawer() {
    Navigator.pop(context);
    openNotifications();
  }

  Future<void> changeAppLanguage(String languageCode) async {
    await context.read<AppProvider>().changeLanguage(languageCode);
  }

  Future<void> logout() async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (error) {
      if (!mounted) return;
      final languageCode = context.read<AppProvider>().languageCode;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localizedText(
            languageCode,
            fr: 'Impossible de se déconnecter.',
            en: 'Unable to sign out.',
            ar: 'تعذر تسجيل الخروج.',
          )),
        ),
      );
    }
  }

  Future<void> generateRecipesWithAI() async {
    if (isGenerating) return;
    final languageCode = context.read<AppProvider>().languageCode;
    setState(() => isGenerating = true);

    try {
      final fridgeItems = await fridgeRepository.getFridgeItems();
      if (!mounted) return;

      if (fridgeItems.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(localizedText(
              languageCode,
              fr: 'Votre frigo est vide ! Ajoutez des ingrédients.',
              en: 'Your fridge is empty! Add some ingredients.',
              ar: 'ثلاجتك فارغة! أضف بعض المكونات.',
            )),
          ),
        );
        return;
      }

      final ingredients = await ingredientRepository.getIngredients();
      final ingredientNames = {
        for (final ingredient in ingredients) ingredient.id: ingredient.name,
      };
      final availableIngredients = fridgeItems.map((item) {
        final name = ingredientNames[item.ingredientId] ?? item.ingredientId;
        return '$name : ${formatQuantity(item.quantity)} ${item.unit}';
      }).toList();

      debugPrint(
        'FridgeChef : ${availableIngredients.length} ingrédients envoyés à Gemini.',
      );
      debugPrint('FridgeChef : langue Gemini = $languageCode');

      final jsonResponse = await recipeAIService.generateRecipes(
        availableIngredients,
        languageCode: languageCode,
      );
      final generatedRecipes =
          GeneratedRecipe.fromGeminiResponse(jsonResponse);
      if (!mounted) return;

      await Navigator.push<void>(
        context,
        AppPageTransitions.fadeSlide<void>(
          GeneratedRecipesScreen(recipes: generatedRecipes),
        ),
      );
    } catch (error) {
      debugPrint('Erreur FridgeChef AI : $error');
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(localizedText(
            languageCode,
            fr: 'Erreur Gemini AI',
            en: 'Gemini AI error',
            ar: 'خطأ في Gemini AI',
          )),
          content: SingleChildScrollView(
            child: SelectableText(error.toString()),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(localizedText(
                languageCode,
                fr: 'Fermer',
                en: 'Close',
                ar: 'إغلاق',
              )),
            ),
          ],
        ),
      );
    } finally {
      if (mounted) setState(() => isGenerating = false);
    }
  }

  Widget buildDrawer(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<AppProvider>();
    final languageCode = provider.languageCode;
    final isDarkMode = provider.isDarkMode;
    final colors = Theme.of(context).colorScheme;
    final accent = isDarkMode ? colors.primary : AppColors.primary;
    final user = FirebaseAuth.instance.currentUser;
    final displayName = user?.displayName?.trim().isNotEmpty == true
        ? user!.displayName!.trim()
        : 'Chef';

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              color: accent.withValues(alpha: 0.10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.restaurant_menu, size: 52, color: accent),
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
                    user?.email ?? '',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 10),
                children: [
                  ListTile(
                    leading: Icon(Icons.home_outlined, color: accent),
                    title: Text(localizedText(
                      languageCode,
                      fr: 'Accueil',
                      en: 'Home',
                      ar: 'الرئيسية',
                    )),
                    selected: selectedIndex == 0,
                    selectedColor: accent,
                    onTap: () => selectTabFromDrawer(0),
                  ),
                  ListTile(
                    leading: Icon(Icons.kitchen_outlined, color: accent),
                    title: Text(l10n.myFridge),
                    selected: selectedIndex == 1,
                    selectedColor: accent,
                    onTap: () => selectTabFromDrawer(1),
                  ),
                  ListTile(
                    leading: Icon(Icons.list_alt_outlined, color: accent),
                    title: Text(l10n.ingredients),
                    selected: selectedIndex == 2,
                    selectedColor: accent,
                    onTap: () => selectTabFromDrawer(2),
                  ),
                  ListTile(
                    leading: Icon(Icons.travel_explore_outlined, color: accent),
                    title: Text(localizedText(
                      languageCode,
                      fr: 'Découvrir des recettes',
                      en: 'Discover recipes',
                      ar: 'اكتشف وصفات',
                    )),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: openDiscoverFromDrawer,
                  ),
                  ListTile(
                    leading: Icon(Icons.notifications_outlined, color: accent),
                    title: Text(localizedText(
                      languageCode,
                      fr: 'Notifications',
                      en: 'Notifications',
                      ar: 'الإشعارات',
                    )),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: openNotificationsFromDrawer,
                  ),
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        l10n.settings,
                        style: TextStyle(
                          color: accent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.person_outline, color: accent),
                    title: Text(localizedText(
                      languageCode,
                      fr: 'Mon profil',
                      en: 'My profile',
                      ar: 'ملفي الشخصي',
                    )),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: openProfileFromDrawer,
                  ),
                  // New: a REAL Settings page, not only inline controls.
                  ListTile(
                    leading: Icon(Icons.settings_outlined, color: accent),
                    title: Text(l10n.settings),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: openSettingsFromDrawer,
                  ),
                  ListTile(
                    leading: Icon(Icons.info_outline, color: accent),
                    title: Text(localizedText(
                      languageCode,
                      fr: 'À propos de FridgeChef',
                      en: 'About FridgeChef',
                      ar: 'حول FridgeChef',
                    )),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: openAboutFromDrawer,
                  ),
                  ListTile(
                    leading: Icon(Icons.language_outlined, color: accent),
                    title: Text(l10n.language),
                    subtitle: Text(switch (languageCode) {
                      'en' => 'English',
                      'ar' => 'العربية',
                      _ => 'Français',
                    }),
                    trailing: PopupMenuButton<String>(
                      tooltip: l10n.language,
                      initialValue: languageCode,
                      icon: const Icon(Icons.arrow_drop_down),
                      onSelected: changeAppLanguage,
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'fr', child: Text('🇫🇷 Français')),
                        PopupMenuItem(value: 'en', child: Text('🇬🇧 English')),
                        PopupMenuItem(value: 'ar', child: Text('🇹🇳 العربية')),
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
                    title: Text(isDarkMode ? l10n.darkMode : l10n.lightMode),
                    value: isDarkMode,
                    activeThumbColor: accent,
                    onChanged: (_) => context.read<AppProvider>().toggleTheme(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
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

  PreferredSizeWidget buildHomeAppBar(
    AppLocalizations l10n,
    AppProvider provider,
    Color accent,
  ) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return AppBar(
      title: Text(
        l10n.appName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: accent, fontWeight: FontWeight.bold),
      ),
      actions: [
        IconButton(
          tooltip: localizedText(
            provider.languageCode,
            fr: 'Notifications',
            en: 'Notifications',
            ar: 'الإشعارات',
          ),
          onPressed: openNotifications,
          icon: Icon(Icons.notifications_outlined, color: accent),
        ),
        if (!compact) ...[
          PopupMenuButton<String>(
            tooltip: l10n.language,
            icon: Icon(Icons.language_outlined, color: accent),
            initialValue: provider.languageCode,
            onSelected: changeAppLanguage,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'fr', child: Text('🇫🇷 Français')),
              PopupMenuItem(value: 'en', child: Text('🇬🇧 English')),
              PopupMenuItem(value: 'ar', child: Text('🇹🇳 العربية')),
            ],
          ),
          IconButton(
            tooltip: provider.isDarkMode ? l10n.lightMode : l10n.darkMode,
            onPressed: () => context.read<AppProvider>().toggleTheme(),
            icon: Icon(
              provider.isDarkMode
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              color: accent,
            ),
          ),
          IconButton(
            tooltip: l10n.logout,
            onPressed: isGenerating ? null : logout,
            icon: Icon(Icons.logout, color: accent),
          ),
        ],
      ],
    );
  }

  Widget buildHomeBody(
    AppLocalizations l10n,
    Color cardColor,
    Color mainTextColor,
    Color secondaryTextColor,
    Color accentColor,
  ) {
    final user = FirebaseAuth.instance.currentUser;
    final name = user?.displayName?.trim().isNotEmpty == true
        ? user!.displayName!.trim()
        : 'Chef';

    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _reveal(
                  start: 0.0,
                  end: 0.50,
                  child: Column(
                    children: [
                      Icon(Icons.restaurant_menu, size: 75, color: accentColor),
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
                  style: TextStyle(fontSize: 16, color: secondaryTextColor),
                ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                _reveal(
                  start: 0.18,
                  end: 0.72,
                  child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.kitchen_outlined, color: accentColor, size: 50),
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
                ),
                const SizedBox(height: 24),
                _reveal(
                  start: 0.3,
                  end: 0.82,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                SizedBox(
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed: isGenerating ? null : () => selectTab(1),
                    icon: const Icon(Icons.kitchen_outlined),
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
                SizedBox(
                  height: 55,
                  child: OutlinedButton.icon(
                    onPressed: isGenerating ? null : () => selectTab(2),
                    icon: const Icon(Icons.list_alt_outlined),
                    label: Text(l10n.viewIngredients),
                  ),
                ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _reveal(
                  start: 0.45,
                  end: 1.0,
                  child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: accentColor.withValues(alpha: 0.15),
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.auto_awesome, color: accentColor, size: 42),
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
                          onPressed: isGenerating ? null : generateRecipesWithAI,
                          icon: isGenerating
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.auto_awesome),
                          label: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            switchInCurve: Curves.easeOut,
                            switchOutCurve: Curves.easeIn,
                            child: Text(
                              isGenerating ? l10n.generating : l10n.generateRecipes,
                              key: ValueKey(isGenerating),
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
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

  Widget buildBottomNavigationBar(
    AppLocalizations l10n,
    AppProvider provider,
    Color accent,
  ) {
    return BottomNavigationBar(
      currentIndex: selectedIndex,
      onTap: selectTab,
      type: BottomNavigationBarType.fixed,
      backgroundColor: provider.isDarkMode
          ? Theme.of(context).colorScheme.surface
          : Colors.white,
      selectedItemColor: accent,
      unselectedItemColor: Theme.of(context).colorScheme.onSurfaceVariant,
      selectedFontSize: 12,
      unselectedFontSize: 11,
      showSelectedLabels: true,
      showUnselectedLabels: true,
      items: [
        BottomNavigationBarItem(
          icon: const Icon(Icons.home_outlined),
          activeIcon: const Icon(Icons.home),
          label: localizedText(
            provider.languageCode,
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
        BottomNavigationBarItem(
          icon: const Icon(Icons.travel_explore_outlined),
          activeIcon: const Icon(Icons.travel_explore),
          label: localizedText(
            provider.languageCode,
            fr: 'Découvrir',
            en: 'Discover',
            ar: 'اكتشف',
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<AppProvider>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDarkMode = provider.isDarkMode;
    final background = isDarkMode
        ? theme.scaffoldBackgroundColor
        : AppColors.background;
    final cardColor = isDarkMode ? colors.surface : Colors.white;
    final foreground = isDarkMode ? colors.onSurface : AppColors.textPrimary;
    final secondary = isDarkMode
        ? colors.onSurfaceVariant
        : Colors.grey.shade600;
    final accent = isDarkMode ? colors.primary : AppColors.primary;

    return Scaffold(
      backgroundColor: background,
      drawer: selectedIndex == 0 ? buildDrawer(context) : null,
      appBar: selectedIndex == 0
          ? buildHomeAppBar(l10n, provider, accent)
          : null,
      body: IndexedStack(
        index: selectedIndex,
        children: [
          buildHomeBody(l10n, cardColor, foreground, secondary, accent),
          const MyFridgeScreen(),
          const IngredientsScreen(),
          const DiscoverNestedTab(),
        ],
      ),
      bottomNavigationBar: buildBottomNavigationBar(l10n, provider, accent),
    );
  }
}
