import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/ingredient_translator.dart';
import '../../../core/widgets/animated_reveal.dart';
import '../../../l10n/app_localizations.dart';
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
  final FridgeRepository fridgeRepository = FridgeRepository();
  final IngredientRepository ingredientRepository = IngredientRepository();

  late final Stream<List<FridgeItem>> fridgeStream;
  late final Stream<List<Ingredient>> ingredientStream;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    fridgeStream = fridgeRepository.watchFridgeItems();
    ingredientStream = ingredientRepository.watchIngredients();
  }

  String get languageCode => Localizations.localeOf(context).languageCode;

  String localizedText(String fr, String en, String ar) => switch (languageCode) {
    'en' => en,
    'ar' => ar,
    _ => fr,
  };

  String translatedName(String name) => IngredientTranslator.translate(name, languageCode);

  String formatQuantity(double n) => n == n.roundToDouble() ? n.toInt().toString() : n.toString();

  String formatUnit(String unit, double quantity) {
    if (unit != 'piece') return unit;
    return localizedText(
      quantity == 1 ? 'pièce' : 'pièces',
      quantity == 1 ? 'piece' : 'pieces',
      quantity == 1 ? 'قطعة' : 'قطع',
    );
  }

  Color accent(BuildContext context) {
    final t = Theme.of(context);
    return t.brightness == Brightness.dark ? t.colorScheme.primary : AppColors.primary;
  }

  void showMessage(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red.shade700 : accent(context),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<FridgeItem?> showIngredientForm({
    required Ingredient ingredient,
    FridgeItem? existingItem,
  }) async {
    final controller = TextEditingController(
      text: existingItem == null ? '1' : formatQuantity(existingItem.quantity),
    );
    final formKey = GlobalKey<FormState>();
    var unit = existingItem?.unit ?? 'piece';
    final l10n = AppLocalizations.of(context)!;
    final name = translatedName(ingredient.name);

    final result = await showDialog<FridgeItem>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, updateDialog) => AlertDialog(
          title: Text('${existingItem == null ? l10n.addIngredient : l10n.edit} $name'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: controller,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: l10n.quantity, border: const OutlineInputBorder()),
                  validator: (s) {
                    final value = double.tryParse((s ?? '').trim().replaceAll(',', '.'));
                    if (value == null || !value.isFinite || value <= 0) {
                      return localizedText(
                        'Veuillez saisir une quantité positive.',
                        'Please enter a positive quantity.',
                        'يرجى إدخال كمية موجبة.',
                      );
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: unit,
                  decoration: InputDecoration(labelText: l10n.unit, border: const OutlineInputBorder()),
                  items: [
                    DropdownMenuItem(value: 'piece', child: Text(localizedText('Pièce', 'Piece', 'قطعة'))),
                    DropdownMenuItem(value: 'g', child: Text(localizedText('Gramme (g)', 'Gram (g)', 'غرام (g)'))),
                    DropdownMenuItem(value: 'ml', child: Text(localizedText('Millilitre (ml)', 'Milliliter (ml)', 'ملليلتر (ml)'))),
                  ],
                  onChanged: (value) {
                    if (value != null) updateDialog(() => unit = value);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(l10n.cancel)),
            ElevatedButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                Navigator.pop(
                  dialogContext,
                  FridgeItem(
                    ingredientId: ingredient.id,
                    quantity: double.parse(controller.text.trim().replaceAll(',', '.')),
                    unit: unit,
                  ),
                );
              },
              child: Text(existingItem == null ? l10n.addIngredient : l10n.save),
            ),
          ],
        ),
      ),
    );
    Future<void>.delayed(const Duration(milliseconds: 400), controller.dispose);
    return result;
  }

  Future<void> addIngredient(Ingredient ingredient) async {
    final item = await showIngredientForm(ingredient: ingredient);
    if (item == null || !mounted) return;
    setState(() => isSaving = true);
    try {
      await fridgeRepository.addIngredient(item);
      if (!mounted) return;
      showMessage(localizedText(
        '${translatedName(ingredient.name)} ajouté au frigo !',
        '${translatedName(ingredient.name)} added to your fridge!',
        'تمت إضافة ${translatedName(ingredient.name)} إلى الثلاجة!',
      ));
    } catch (e) {
      debugPrint('FridgeChef add ingredient: $e');
      if (mounted) {
        showMessage(
          localizedText(
            "Impossible d'ajouter cet ingrédient.",
            'Unable to add this ingredient.',
            'تعذرت إضافة هذا المكون.',
          ),
          error: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  Future<void> editIngredient(Ingredient ingredient, FridgeItem current) async {
    final result = await showIngredientForm(ingredient: ingredient, existingItem: current);
    if (result == null || !mounted) return;
    setState(() => isSaving = true);
    try {
      await fridgeRepository.updateIngredient(
        ingredientId: result.ingredientId,
        quantity: result.quantity,
        unit: result.unit,
      );
      if (mounted) {
        showMessage(localizedText(
          'Ingrédient modifié !',
          'Ingredient updated!',
          'تم تعديل المكون!',
        ));
      }
    } catch (e) {
      debugPrint('FridgeChef edit ingredient: $e');
      if (mounted) {
        showMessage(
          localizedText(
            'Impossible de modifier cet ingrédient.',
            'Unable to update this ingredient.',
            'تعذر تعديل هذا المكون.',
          ),
          error: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  Future<void> deleteIngredient(Ingredient ingredient) async {
    final l10n = AppLocalizations.of(context)!;
    final name = translatedName(ingredient.name);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(localizedText(
          'Supprimer cet ingrédient ?',
          'Delete this ingredient?',
          'هل تريد حذف هذا المكون؟',
        )),
        content: Text(localizedText(
          'Voulez-vous retirer $name de votre frigo ?',
          'Remove $name from your fridge?',
          'هل تريد إزالة $name من ثلاجتك؟',
        )),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l10n.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.delete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => isSaving = true);
    try {
      await fridgeRepository.deleteIngredient(ingredient.id);
      if (mounted) {
        showMessage(localizedText(
          'Ingrédient supprimé du frigo.',
          'Ingredient removed from your fridge.',
          'تم حذف المكون من الثلاجة.',
        ));
      }
    } catch (e) {
      debugPrint('FridgeChef delete ingredient: $e');
      if (mounted) {
        showMessage(
          localizedText(
            'Impossible de supprimer cet ingrédient.',
            'Unable to delete this ingredient.',
            'تعذر حذف هذا المكون.',
          ),
          error: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  void openIngredientSelector(List<Ingredient> ingredients, List<FridgeItem> items) {
    final existing = items.map((item) => item.ingredientId).toSet();
    final available = ingredients.where((item) => !existing.contains(item.id)).toList();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SizedBox(
            height: MediaQuery.sizeOf(sheetContext).height * 0.55,
            child: Column(
              children: [
                Text(localizedText('Choisir un ingrédient', 'Choose an ingredient', 'اختر مكونًا'),
                    style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Expanded(
                  child: available.isEmpty
                      ? Center(
                          child: Text(localizedText(
                            'Tous les ingrédients sont déjà dans votre frigo.',
                            'All ingredients are already in your fridge.',
                            'جميع المكونات موجودة بالفعل في ثلاجتك.',
                          ), textAlign: TextAlign.center),
                        )
                      : ListView.builder(
                          itemCount: available.length,
                          itemBuilder: (context, index) {
                            final ingredient = available[index];
                            return AnimatedReveal(
                              key: ValueKey('select-${ingredient.id}'),
                              index: index,
                              child: ListTile(
                                leading: Icon(Icons.eco_outlined, color: accent(context)),
                                title: Text(translatedName(ingredient.name)),
                                subtitle: Text(IngredientTranslator.translateCategory(
                                    ingredient.category, languageCode)),
                                trailing: const Icon(Icons.add),
                                onTap: () {
                                  Navigator.pop(sheetContext);
                                  addIngredient(ingredient);
                                },
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final background = dark ? theme.scaffoldBackgroundColor : AppColors.background;
    final card = dark ? colors.surface : Colors.white;
    final fg = dark ? colors.onSurface : AppColors.textPrimary;
    final secondary = colors.onSurfaceVariant;
    final primary = accent(context);

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(title: Text(l10n.myFridge,
          style: TextStyle(color: primary, fontWeight: FontWeight.bold))),
      body: StreamBuilder<List<Ingredient>>(
        stream: ingredientStream,
        builder: (context, ingredientsSnapshot) => StreamBuilder<List<FridgeItem>>(
          stream: fridgeStream,
          builder: (context, fridgeSnapshot) {
            if (ingredientsSnapshot.hasError || fridgeSnapshot.hasError) {
              return Center(child: Text(localizedText(
                'Erreur de chargement Firebase.',
                'Firebase loading error.',
                'حدث خطأ أثناء تحميل البيانات.',
              )));
            }
            if (!ingredientsSnapshot.hasData || !fridgeSnapshot.hasData) {
              return Center(child: CircularProgressIndicator(color: primary));
            }

            final ingredients = ingredientsSnapshot.data!;
            final fridgeItems = fridgeSnapshot.data!;
            final ingredientMap = {for (final ingredient in ingredients) ingredient.id: ingredient};

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 550),
                child: Column(
                  children: [
                    AnimatedReveal(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(localizedText(
                              '${fridgeItems.length} ingrédient(s) dans mon frigo',
                              '${fridgeItems.length} ingredient(s) in my fridge',
                              '${fridgeItems.length} مكونات في ثلاجتي',
                            ), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: fg)),
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 52,
                              child: ElevatedButton.icon(
                                onPressed: isSaving ? null : () => openIngredientSelector(ingredients, fridgeItems),
                                icon: const Icon(Icons.add),
                                label: Text(l10n.addIngredient),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (isSaving) LinearProgressIndicator(color: primary),
                    Expanded(
                      child: fridgeItems.isEmpty
                          ? AnimatedReveal(child: Center(child: Text(l10n.emptyFridge,
                              style: TextStyle(fontSize: 18, color: fg))))
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              itemCount: fridgeItems.length,
                              itemBuilder: (context, index) {
                                final item = fridgeItems[index];
                                final ingredient = ingredientMap[item.ingredientId] ?? Ingredient(
                                  id: item.ingredientId,
                                  name: item.ingredientId,
                                  category: '',
                                  imageUrl: '',
                                );
                                return AnimatedReveal(
                                  key: ValueKey('fridge-${item.ingredientId}'),
                                  index: index,
                                  child: Card(
                                    color: card,
                                    margin: const EdgeInsets.only(bottom: 12),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                    child: Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Row(
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(8),
                                            child: Icon(Icons.kitchen_outlined, color: primary),
                                          ),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(translatedName(ingredient.name),
                                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: fg)),
                                                const SizedBox(height: 4),
                                                Text('${formatQuantity(item.quantity)} ${formatUnit(item.unit, item.quantity)}',
                                                    style: TextStyle(color: secondary)),
                                              ],
                                            ),
                                          ),
                                          IconButton(
                                            tooltip: l10n.edit,
                                            onPressed: isSaving ? null : () => editIngredient(ingredient, item),
                                            icon: Icon(Icons.edit_outlined, color: primary),
                                          ),
                                          IconButton(
                                            tooltip: l10n.delete,
                                            onPressed: isSaving ? null : () => deleteIngredient(ingredient),
                                            icon: const Icon(Icons.delete_outline, color: Colors.red),
                                          ),
                                        ],
                                      ),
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
        ),
      ),
    );
  }
}
