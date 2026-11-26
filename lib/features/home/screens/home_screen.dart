
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/providers/app_provider.dart';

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
  final FridgeRepository fridgeRepository = FridgeRepository();

  final IngredientRepository ingredientRepository =
      IngredientRepository();

  final RecipeAIService recipeAIService = RecipeAIService();

  bool isGenerating = false;

  // -----------------------------------
  // DÉCONNEXION
  // -----------------------------------

  Future<void> logout() async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible de se déconnecter.'),
        ),
      );
    }
  }

  // -----------------------------------
  // NAVIGATION
  // -----------------------------------

  void openMyFridge() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const MyFridgeScreen(),
      ),
    );
  }

  void openIngredients() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const IngredientsScreen(),
      ),
    );
  }

  // -----------------------------------
  // FORMATAGE DES QUANTITÉS
  // -----------------------------------

  String formatQuantity(double quantity) {
    return quantity == quantity.roundToDouble()
        ? quantity.toInt().toString()
        : quantity.toString();
  }

  // -----------------------------------
  // GÉNÉRATION DES RECETTES AVEC GEMINI
  // -----------------------------------

  Future<void> generateRecipesWithAI() async {
    if (isGenerating) return;

    setState(() {
      isGenerating = true;
    });

    try {
      // 1. Lire le frigo de l'utilisateur connecté
      final fridgeItems =
          await fridgeRepository.getFridgeItems();

      if (!mounted) return;

      if (fridgeItems.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Votre frigo est vide ! Ajoutez des ingrédients.',
            ),
          ),
        );

        return;
      }

      // 2. Lire le catalogue Firestore
      final ingredients =
          await ingredientRepository.getIngredients();

      final ingredientNames = {
        for (final ingredient in ingredients)
          ingredient.id: ingredient.name,
      };

      // 3. Construire la liste destinée à Gemini
      final availableIngredients = fridgeItems.map((item) {
        final name =
            ingredientNames[item.ingredientId] ??
                item.ingredientId;

        return '$name : ${formatQuantity(item.quantity)} '
            '${item.unit}';
      }).toList();

      debugPrint(
        'FridgeChef : ${availableIngredients.length} '
        'ingrédients envoyés à Gemini.',
      );

      // 4. Générer les recettes
      final jsonResponse =
          await recipeAIService.generateRecipes(
        availableIngredients,
      );

      // 5. Convertir le JSON en objets Dart
      final generatedRecipes =
          GeneratedRecipe.fromGeminiResponse(jsonResponse);

      if (!mounted) return;

      debugPrint(
        'FridgeChef : ${generatedRecipes.length} '
        'recettes générées.',
      );

      // 6. Ouvrir la page des recettes
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => GeneratedRecipesScreen(
            recipes: generatedRecipes,
          ),
        ),
      );
    } catch (e) {
      debugPrint('Erreur FridgeChef AI : $e');

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Erreur Gemini AI'),
            content: SingleChildScrollView(
              child: SelectableText(e.toString()),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text('Fermer'),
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

  // -----------------------------------
  // INTERFACE
  // -----------------------------------

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    final name = user?.displayName?.trim().isNotEmpty == true
        ? user!.displayName!.trim()
        : 'Chef';

    // Provider écoute les changements du thème.
    final appProvider = context.watch<AppProvider>();

    final isDarkMode = appProvider.isDarkMode;

    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    // Couleurs compatibles avec les deux thèmes.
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

      // -----------------------------------
      // BARRE SUPÉRIEURE
      // -----------------------------------

      appBar: AppBar(
        title: Text(
          'FridgeChef',
          style: TextStyle(
            color: accentColor,
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: [
          // Bouton thème clair/sombre
          IconButton(
            tooltip: isDarkMode
                ? 'Activer le mode clair'
                : 'Activer le mode sombre',
            onPressed: () {
              context.read<AppProvider>().toggleTheme();
            },
            icon: Icon(
              isDarkMode
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              color: accentColor,
            ),
          ),

          // Déconnexion
          IconButton(
            tooltip: 'Se déconnecter',
            onPressed: isGenerating ? null : logout,
            icon: Icon(
              Icons.logout,
              color: accentColor,
            ),
          ),
        ],
      ),

      // -----------------------------------
      // CONTENU PRINCIPAL
      // -----------------------------------

      body: SafeArea(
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
                  // Logo
                  Icon(
                    Icons.restaurant_menu,
                    size: 75,
                    color: accentColor,
                  ),

                  const SizedBox(height: 20),

                  // Bienvenue
                  Text(
                    'Bonjour $name !',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: mainTextColor,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    'Bienvenue dans votre cuisine intelligente.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: secondaryTextColor,
                    ),
                  ),

                  const SizedBox(height: 30),

                  // -----------------------------------
                  // CARTE MON FRIGO
                  // -----------------------------------

                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(20),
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
                          'Mon Frigo',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: mainTextColor,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          'Gérez vos ingrédients et découvrez '
                          'ce que vous pouvez cuisiner.',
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

                  // Ouvrir Mon Frigo
                  SizedBox(
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: isGenerating
                          ? null
                          : openMyFridge,
                      icon: const Icon(
                        Icons.kitchen_outlined,
                      ),
                      label: const Text(
                        'Ouvrir mon frigo',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Catalogue
                  SizedBox(
                    height: 55,
                    child: OutlinedButton.icon(
                      onPressed: isGenerating
                          ? null
                          : openIngredients,
                      icon: const Icon(
                        Icons.list_alt_outlined,
                      ),
                      label: const Text(
                        'Voir les ingrédients',
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // -----------------------------------
                  // CARTE CHEF IA
                  // -----------------------------------

                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(20),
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
                          'Votre Chef IA',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: mainTextColor,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'Gemini analyse votre frigo '
                          'et vous propose des recettes '
                          'personnalisées.',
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
                                  ? 'Génération en cours...'
                                  : 'Générer mes recettes avec IA',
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
      ),
    );
  }
}
