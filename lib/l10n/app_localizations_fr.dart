// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'FridgeChef';

  @override
  String get appTagline => 'Cuisinez avec ce que vous avez !';

  @override
  String get welcomeBack => 'Bon retour !';

  @override
  String get loginSubtitle => 'Connectez-vous pour découvrir vos recettes.';

  @override
  String get email => 'Adresse e-mail';

  @override
  String get password => 'Mot de passe';

  @override
  String get login => 'Se connecter';

  @override
  String get continueWithGoogle => 'Continuer avec Google';

  @override
  String get or => 'OU';

  @override
  String get noAccount => 'Pas encore de compte ?';

  @override
  String get register => 'S\'inscrire';

  @override
  String get logout => 'Se déconnecter';

  @override
  String welcomeChef(String name) {
    return 'Bonjour $name !';
  }

  @override
  String get homeSubtitle => 'Bienvenue dans votre cuisine intelligente.';

  @override
  String get myFridge => 'Mon Frigo';

  @override
  String get fridgeDescription => 'Gérez vos ingrédients et découvrez ce que vous pouvez cuisiner.';

  @override
  String get openFridge => 'Ouvrir mon frigo';

  @override
  String get ingredients => 'Ingrédients';

  @override
  String get viewIngredients => 'Voir les ingrédients';

  @override
  String get searchIngredient => 'Rechercher un ingrédient...';

  @override
  String get addIngredient => 'Ajouter un ingrédient';

  @override
  String get quantity => 'Quantité';

  @override
  String get unit => 'Unité';

  @override
  String get edit => 'Modifier';

  @override
  String get delete => 'Supprimer';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get aiChef => 'Votre Chef IA';

  @override
  String get aiDescription => 'Gemini analyse votre frigo et vous propose des recettes personnalisées.';

  @override
  String get generateRecipes => 'Générer mes recettes avec IA';

  @override
  String get generating => 'Génération en cours...';

  @override
  String get aiRecipes => 'Mes recettes IA';

  @override
  String get viewRecipe => 'Voir la recette';

  @override
  String get requiredIngredients => 'Ingrédients nécessaires';

  @override
  String get preparation => 'Préparation';

  @override
  String get finish => 'Terminer';

  @override
  String get settings => 'Paramètres';

  @override
  String get language => 'Langue';

  @override
  String get lightMode => 'Mode clair';

  @override
  String get darkMode => 'Mode sombre';

  @override
  String get noIngredients => 'Aucun ingrédient trouvé.';

  @override
  String get emptyFridge => 'Votre frigo est vide !';

  @override
  String get noRecipes => 'Aucune recette générée.';

  @override
  String get loading => 'Chargement...';

  @override
  String get error => 'Une erreur est survenue.';

  @override
  String get fullName => 'Nom complet';

  @override
  String get confirmPassword => 'Confirmer le mot de passe';

  @override
  String get alreadyAccount => 'Déjà un compte ?';

  @override
  String get registerSubtitle => 'Créez votre compte pour commencer.';

  @override
  String get createAccount => 'Créer mon compte';

  @override
  String get requiredField => 'Ce champ est obligatoire.';

  @override
  String get invalidEmail => 'Veuillez saisir une adresse e-mail valide.';

  @override
  String get passwordRequired => 'Veuillez saisir votre mot de passe.';

  @override
  String get passwordTooShort => 'Le mot de passe doit contenir au moins 6 caractères.';

  @override
  String get passwordMismatch => 'Les mots de passe ne correspondent pas.';

  @override
  String get loginSuccess => 'Connexion réussie !';

  @override
  String get registerSuccess => 'Compte créé avec succès !';

  @override
  String get authBadCredentials => 'Email ou mot de passe incorrect.';

  @override
  String get authEmailUsed => 'Cette adresse e-mail est déjà utilisée.';

  @override
  String get authWeakPassword => 'Mot de passe trop faible.';

  @override
  String get authDisabled => 'Ce compte est désactivé.';

  @override
  String get authTooMany => 'Trop de tentatives. Réessayez plus tard.';

  @override
  String get authNetwork => 'Vérifiez votre connexion Internet.';

  @override
  String get authPopupBlocked => 'Autorisez les fenêtres pop-up dans Chrome.';

  @override
  String get authMethodDisabled => 'Cette méthode de connexion est désactivée.';

  @override
  String get authDifferentProvider => 'Ce compte utilise une autre méthode de connexion.';

  @override
  String get authUnauthorizedDomain => 'Ce domaine n’est pas autorisé par Firebase.';

  @override
  String get firebaseError => 'Erreur Firebase';

  @override
  String get genericFailure => 'Une erreur inattendue est survenue.';

  @override
  String get showPassword => 'Afficher le mot de passe';

  @override
  String get hidePassword => 'Masquer le mot de passe';

  @override
  String fridgeCount(int count) {
    return '$count ingrédient(s) dans mon frigo';
  }

  @override
  String get chooseIngredient => 'Choisir un ingrédient';

  @override
  String get allIngredientsAdded => 'Tous les ingrédients sont déjà dans votre frigo.';

  @override
  String addNamedIngredient(String name) {
    return 'Ajouter $name';
  }

  @override
  String editNamedIngredient(String name) {
    return 'Modifier $name';
  }

  @override
  String ingredientAdded(String name) {
    return '$name ajouté au frigo !';
  }

  @override
  String ingredientUpdated(String name) {
    return '$name modifié !';
  }

  @override
  String ingredientDeleted(String name) {
    return '$name supprimé du frigo.';
  }

  @override
  String get deleteIngredientTitle => 'Supprimer cet ingrédient ?';

  @override
  String deleteIngredientQuestion(String name) {
    return 'Retirer $name du frigo ?';
  }

  @override
  String get quantityPositive => 'Veuillez saisir une quantité positive.';

  @override
  String get quantityMissing => 'Veuillez saisir une quantité.';

  @override
  String get piece => 'Pièce';

  @override
  String get gram => 'Gramme (g)';

  @override
  String get milliliter => 'Millilitre (ml)';

  @override
  String piecesUnit(String count) {
    return '$count pièces';
  }

  @override
  String singlePieceUnit(String count) {
    return '$count pièce';
  }

  @override
  String get fridgeLoadError => 'Erreur de chargement Firebase.';

  @override
  String get fridgeEmptyHint => 'Ajoutez votre premier ingrédient.';

  @override
  String get operationFailure => 'Opération impossible. Veuillez réessayer.';

  @override
  String ingredientCount(int shown, int total) {
    return '$shown ingrédient(s) affiché(s) sur $total';
  }

  @override
  String get noSearchResults => 'Aucun ingrédient trouvé.';

  @override
  String get tryOtherSearch => 'Essayez un autre nom ou une autre catégorie.';

  @override
  String get catalogEmpty => 'Le catalogue est vide.';

  @override
  String get clearSearch => 'Effacer la recherche';

  @override
  String get ingredientCatalog => 'Mes ingrédients';

  @override
  String get availableAi => 'Indiqué disponible';

  @override
  String get missingIngredient => 'Ingrédient manquant';

  @override
  String get aiAvailabilityNotice => 'Disponibilité indiquée par l’IA (à vérifier avec votre frigo).';

  @override
  String recipeCount(int count) {
    return '$count recette(s) générée(s) selon votre frigo';
  }

  @override
  String recipeIngredientCount(int count) {
    return '$count ingrédients';
  }

  @override
  String get aiResultTitle => 'Votre Chef IA a cuisiné pour vous !';

  @override
  String get noRecipesHint => 'Ajoutez des ingrédients et réessayez.';
}
