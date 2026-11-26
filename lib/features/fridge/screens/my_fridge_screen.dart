
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

import '../../ingredients/models/ingredient.dart';
import '../../ingredients/repositories/ingredient_repository.dart';

import '../models/fridge_item.dart';
import '../repositories/fridge_repository.dart';

class MyFridgeScreen extends StatefulWidget {
  const MyFridgeScreen({super.key});

  @override
  State<MyFridgeScreen> createState() => _MyFridgeScreenState();
}

class _MyFridgeScreenState extends State<MyFridgeScreen> {
  final FridgeRepository fridgeRepository =
      FridgeRepository();

  final IngredientRepository ingredientRepository =
      IngredientRepository();

  late final Stream<List<FridgeItem>> fridgeStream;
  late final Stream<List<Ingredient>> ingredientStream;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    fridgeStream = fridgeRepository.watchFridgeItems();

    ingredientStream =
        ingredientRepository.watchIngredients();
  }

  // -----------------------------------
  // COULEURS SELON LE THÈME
  // -----------------------------------

  bool getIsDarkMode(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }

  Color getBackgroundColor(BuildContext context) {
    final theme = Theme.of(context);

    return getIsDarkMode(context)
        ? theme.scaffoldBackgroundColor
        : AppColors.background;
  }

  Color getCardColor(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return getIsDarkMode(context)
        ? colors.surface
        : Colors.white;
  }

  Color getTextColor(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return getIsDarkMode(context)
        ? colors.onSurface
        : AppColors.textPrimary;
  }

  Color getSecondaryTextColor(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return getIsDarkMode(context)
        ? colors.onSurfaceVariant
        : Colors.grey.shade600;
  }

  Color getAccentColor(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return getIsDarkMode(context)
        ? colors.primary
        : AppColors.primary;
  }

  // -----------------------------------
  // FORMATAGE
  // -----------------------------------

  String formatQuantity(double quantity) {
    return quantity == quantity.roundToDouble()
        ? quantity.toInt().toString()
        : quantity.toString();
  }

  String formatUnit(String unit, double quantity) {
    if (unit == 'piece') {
      return quantity > 1 ? 'pièces' : 'pièce';
    }

    return unit;
  }

  // -----------------------------------
  // MESSAGES
  // -----------------------------------

  void showMessage(
    String message, {
    bool error = false,
  }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error
            ? Colors.red.shade700
            : Theme.of(context).colorScheme.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // -----------------------------------
  // VALIDATION DE QUANTITÉ
  // -----------------------------------

  String? validateQuantity(String? value) {
    final rawValue = value?.trim() ?? '';

    if (rawValue.isEmpty) {
      return 'Veuillez saisir une quantité.';
    }

    final quantity = double.tryParse(
      rawValue.replaceAll(',', '.'),
    );

    if (quantity == null ||
        !quantity.isFinite ||
        quantity <= 0) {
      return 'Veuillez saisir une quantité positive.';
    }

    return null;
  }

  // -----------------------------------
  // FORMULAIRE AJOUT / MODIFICATION
  // -----------------------------------

  Future<FridgeItem?> showIngredientForm({
    required Ingredient ingredient,
    FridgeItem? existingItem,
  }) async {
    final formKey = GlobalKey<FormState>();

    final controller = TextEditingController(
      text: existingItem == null
          ? '1'
          : formatQuantity(existingItem.quantity),
    );

    String unit = existingItem?.unit ?? 'piece';

    final result = await showDialog<FridgeItem>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final accentColor = getAccentColor(context);

            return AlertDialog(
              title: Text(
                existingItem == null
                    ? 'Ajouter ${ingredient.name}'
                    : 'Modifier ${ingredient.name}',
                style: TextStyle(
                  color: getTextColor(context),
                  fontWeight: FontWeight.bold,
                ),
              ),

              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Quantité
                    TextFormField(
                      controller: controller,
                      autofocus: true,
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: validateQuantity,
                      decoration: InputDecoration(
                        labelText: 'Quantité',
                        prefixIcon: Icon(
                          Icons.numbers,
                          color: accentColor,
                        ),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(12),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Unité
                    DropdownButtonFormField<String>(
                      initialValue: unit,
                      decoration: InputDecoration(
                        labelText: 'Unité',
                        prefixIcon: Icon(
                          Icons.scale_outlined,
                          color: accentColor,
                        ),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(12),
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'piece',
                          child: Text('Pièce'),
                        ),
                        DropdownMenuItem(
                          value: 'g',
                          child: Text('Gramme (g)'),
                        ),
                        DropdownMenuItem(
                          value: 'ml',
                          child: Text('Millilitre (ml)'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            unit = value;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),

              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Annuler'),
                ),

                ElevatedButton(
                  onPressed: () {
                    if (!formKey.currentState!.validate()) {
                      return;
                    }

                    final quantity = double.parse(
                      controller.text
                          .trim()
                          .replaceAll(',', '.'),
                    );

                    Navigator.pop(
                      dialogContext,
                      FridgeItem(
                        ingredientId: ingredient.id,
                        quantity: quantity,
                        unit: unit,
                      ),
                    );
                  },
                  child: Text(
                    existingItem == null
                        ? 'Ajouter'
                        : 'Enregistrer',
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    // Éviter la libération du contrôleur
    // pendant l'animation de fermeture.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(
        const Duration(milliseconds: 400),
        controller.dispose,
      );
    });

    return result;
  }

  // -----------------------------------
  // AJOUTER UN INGRÉDIENT
  // -----------------------------------

  Future<void> addIngredient(
    Ingredient ingredient,
  ) async {
    final item = await showIngredientForm(
      ingredient: ingredient,
    );

    if (item == null || !mounted) return;

    setState(() {
      isSaving = true;
    });

    try {
      await fridgeRepository.addIngredient(item);

      showMessage(
        '${ingredient.name} ajouté au frigo !',
      );
    } catch (e) {
      showMessage(
        "Impossible d'ajouter cet ingrédient : $e",
        error: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  // -----------------------------------
  // MODIFIER UN INGRÉDIENT
  // -----------------------------------

  Future<void> editIngredient(
    Ingredient ingredient,
    FridgeItem existingItem,
  ) async {
    final updated = await showIngredientForm(
      ingredient: ingredient,
      existingItem: existingItem,
    );

    if (updated == null || !mounted) return;

    setState(() {
      isSaving = true;
    });

    try {
      await fridgeRepository.updateIngredient(
        ingredientId: updated.ingredientId,
        quantity: updated.quantity,
        unit: updated.unit,
      );

      showMessage(
        '${ingredient.name} modifié !',
      );
    } catch (e) {
      showMessage(
        'Impossible de modifier cet ingrédient : $e',
        error: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  // -----------------------------------
  // SUPPRIMER UN INGRÉDIENT
  // -----------------------------------

  Future<void> deleteIngredient(
    Ingredient ingredient,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Supprimer cet ingrédient ?',
          ),
          content: Text(
            'Voulez-vous retirer ${ingredient.name} '
            'de votre frigo ?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Supprimer',
                style: TextStyle(
                  color: Colors.red,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      isSaving = true;
    });

    try {
      await fridgeRepository.deleteIngredient(
        ingredient.id,
      );

      showMessage(
        '${ingredient.name} supprimé du frigo.',
      );
    } catch (e) {
      showMessage(
        'Impossible de supprimer cet ingrédient : $e',
        error: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  // -----------------------------------
  // SÉLECTIONNER DEPUIS LE CATALOGUE
  // -----------------------------------

  void openIngredientSelector(
    List<Ingredient> ingredients,
    List<FridgeItem> fridgeItems,
  ) {
    final existingIds = fridgeItems
        .map((item) => item.ingredientId)
        .toSet();

    final available = ingredients
        .where(
          (ingredient) =>
              !existingIds.contains(ingredient.id),
        )
        .toList();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        final textColor = getTextColor(sheetContext);
        final secondaryColor =
            getSecondaryTextColor(sheetContext);
        final accentColor =
            getAccentColor(sheetContext);

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              height:
                  MediaQuery.sizeOf(sheetContext).height *
                      0.55,
              child: Column(
                children: [
                  Text(
                    'Choisir un ingrédient',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),

                  const SizedBox(height: 16),

                  Expanded(
                    child: available.isEmpty
                        ? Center(
                            child: Text(
                              'Tous les ingrédients sont déjà '
                              'dans votre frigo.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: secondaryColor,
                              ),
                            ),
                          )
                        : ListView.builder(
                            itemCount: available.length,
                            itemBuilder: (context, index) {
                              final ingredient =
                                  available[index];

                              return ListTile(
                                leading: Icon(
                                  Icons.eco_outlined,
                                  color: accentColor,
                                ),
                                title: Text(
                                  ingredient.name,
                                  style: TextStyle(
                                    color: textColor,
                                    fontWeight:
                                        FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(
                                  ingredient.category,
                                  style: TextStyle(
                                    color: secondaryColor,
                                  ),
                                ),
                                trailing: Icon(
                                  Icons.add_circle_outline,
                                  color: accentColor,
                                ),
                                onTap: () {
                                  Navigator.pop(
                                    sheetContext,
                                  );

                                  addIngredient(
                                    ingredient,
                                  );
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // -----------------------------------
  // INTERFACE PRINCIPALE
  // -----------------------------------

  @override
  Widget build(BuildContext context) {
    final backgroundColor =
        getBackgroundColor(context);

    final cardColor = getCardColor(context);

    final textColor = getTextColor(context);

    final secondaryTextColor =
        getSecondaryTextColor(context);

    final accentColor =
        getAccentColor(context);

    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        title: Text(
          'Mon Frigo',
          style: TextStyle(
            color: accentColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: StreamBuilder<List<Ingredient>>(
        stream: ingredientStream,
        builder: (context, ingredientSnapshot) {
          return StreamBuilder<List<FridgeItem>>(
            stream: fridgeStream,
            builder: (context, fridgeSnapshot) {
              // -----------------------------------
              // ERREUR FIREBASE
              // -----------------------------------

              if (ingredientSnapshot.hasError ||
                  fridgeSnapshot.hasError) {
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
                        const SizedBox(height: 12),
                        Text(
                          'Erreur de chargement Firebase.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: textColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              // -----------------------------------
              // CHARGEMENT
              // -----------------------------------

              if (!ingredientSnapshot.hasData ||
                  !fridgeSnapshot.hasData) {
                return Center(
                  child: CircularProgressIndicator(
                    color: accentColor,
                  ),
                );
              }

              final ingredients =
                  ingredientSnapshot.data!;

              final fridgeItems =
                  fridgeSnapshot.data!;

              final ingredientMap = {
                for (final ingredient in ingredients)
                  ingredient.id: ingredient,
              };

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 550,
                  ),
                  child: Column(
                    children: [
                      // -----------------------------------
                      // EN-TÊTE ET BOUTON AJOUT
                      // -----------------------------------

                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              '${fridgeItems.length} '
                              'ingrédient(s) dans mon frigo',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight:
                                    FontWeight.bold,
                                color: textColor,
                              ),
                            ),

                            const SizedBox(height: 16),

                            SizedBox(
                              height: 52,
                              child: ElevatedButton.icon(
                                onPressed: isSaving
                                    ? null
                                    : () {
                                        openIngredientSelector(
                                          ingredients,
                                          fridgeItems,
                                        );
                                      },
                                icon: const Icon(
                                  Icons.add,
                                ),
                                label: const Text(
                                  'Ajouter un ingrédient',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // -----------------------------------
                      // INDICATEUR SAUVEGARDE
                      // -----------------------------------

                      if (isSaving)
                        LinearProgressIndicator(
                          color: accentColor,
                        ),

                      // -----------------------------------
                      // LISTE DES INGRÉDIENTS
                      // -----------------------------------

                      Expanded(
                        child: fridgeItems.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisSize:
                                      MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.kitchen_outlined,
                                      size: 65,
                                      color: accentColor,
                                    ),
                                    const SizedBox(
                                      height: 16,
                                    ),
                                    Text(
                                      'Votre frigo est vide !',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight:
                                            FontWeight.w600,
                                        color: textColor,
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 8,
                                    ),
                                    Text(
                                      'Ajoutez votre premier '
                                      'ingrédient.',
                                      style: TextStyle(
                                        color:
                                            secondaryTextColor,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.builder(
                                padding:
                                    const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                itemCount:
                                    fridgeItems.length,
                                itemBuilder:
                                    (context, index) {
                                  final item =
                                      fridgeItems[index];

                                  final ingredient =
                                      ingredientMap[
                                          item.ingredientId] ??
                                          Ingredient(
                                            id: item
                                                .ingredientId,
                                            name: item
                                                .ingredientId,
                                            category: '',
                                            imageUrl: '',
                                          );

                                  return Card(
                                    color: cardColor,
                                    margin:
                                        const EdgeInsets.only(
                                      bottom: 12,
                                    ),
                                    shape:
                                        RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(
                                        16,
                                      ),
                                    ),
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.all(
                                        8,
                                      ),
                                      child: Row(
                                        children: [
                                          Padding(
                                            padding:
                                                const EdgeInsets.all(
                                              8,
                                            ),
                                            child: Icon(
                                              Icons
                                                  .kitchen_outlined,
                                              color:
                                                  accentColor,
                                            ),
                                          ),

                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment
                                                      .start,
                                              children: [
                                                Text(
                                                  ingredient
                                                      .name,
                                                  style:
                                                      TextStyle(
                                                    fontSize:
                                                        16,
                                                    fontWeight:
                                                        FontWeight
                                                            .bold,
                                                    color:
                                                        textColor,
                                                  ),
                                                ),

                                                const SizedBox(
                                                  height: 4,
                                                ),

                                                Text(
                                                  '${formatQuantity(item.quantity)} '
                                                  '${formatUnit(item.unit, item.quantity)}',
                                                  style:
                                                      TextStyle(
                                                    color:
                                                        secondaryTextColor,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),

                                          IconButton(
                                            tooltip:
                                                'Modifier',
                                            onPressed:
                                                isSaving
                                                    ? null
                                                    : () {
                                                        editIngredient(
                                                          ingredient,
                                                          item,
                                                        );
                                                      },
                                            icon: Icon(
                                              Icons
                                                  .edit_outlined,
                                              color:
                                                  accentColor,
                                            ),
                                          ),

                                          IconButton(
                                            tooltip:
                                                'Supprimer',
                                            onPressed:
                                                isSaving
                                                    ? null
                                                    : () {
                                                        deleteIngredient(
                                                          ingredient,
                                                        );
                                                      },
                                            icon:
                                                const Icon(
                                              Icons
                                                  .delete_outline,
                                              color:
                                                  Colors.red,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
