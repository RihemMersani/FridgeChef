// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'FridgeChef';

  @override
  String get appTagline => 'Cook with what you have!';

  @override
  String get welcomeBack => 'Welcome back!';

  @override
  String get loginSubtitle => 'Sign in to discover your recipes.';

  @override
  String get email => 'Email address';

  @override
  String get password => 'Password';

  @override
  String get login => 'Sign in';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get or => 'OR';

  @override
  String get noAccount => 'Don\'t have an account?';

  @override
  String get register => 'Sign up';

  @override
  String get logout => 'Sign out';

  @override
  String welcomeChef(String name) {
    return 'Hello $name!';
  }

  @override
  String get homeSubtitle => 'Welcome to your smart kitchen.';

  @override
  String get myFridge => 'My Fridge';

  @override
  String get fridgeDescription => 'Manage your ingredients and discover what you can cook.';

  @override
  String get openFridge => 'Open my fridge';

  @override
  String get ingredients => 'Ingredients';

  @override
  String get viewIngredients => 'Browse ingredients';

  @override
  String get searchIngredient => 'Search for an ingredient...';

  @override
  String get addIngredient => 'Add an ingredient';

  @override
  String get quantity => 'Quantity';

  @override
  String get unit => 'Unit';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get aiChef => 'Your AI Chef';

  @override
  String get aiDescription => 'Gemini analyzes your fridge and suggests personalized recipes.';

  @override
  String get generateRecipes => 'Generate recipes with AI';

  @override
  String get generating => 'Generating...';

  @override
  String get aiRecipes => 'My AI Recipes';

  @override
  String get viewRecipe => 'View recipe';

  @override
  String get requiredIngredients => 'Required ingredients';

  @override
  String get preparation => 'Preparation';

  @override
  String get finish => 'Done';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get lightMode => 'Light mode';

  @override
  String get darkMode => 'Dark mode';

  @override
  String get noIngredients => 'No ingredients found.';

  @override
  String get emptyFridge => 'Your fridge is empty!';

  @override
  String get noRecipes => 'No recipes generated.';

  @override
  String get loading => 'Loading...';

  @override
  String get error => 'An error occurred.';

  @override
  String get fullName => 'Full name';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get alreadyAccount => 'Already have an account?';

  @override
  String get registerSubtitle => 'Create your account to get started.';

  @override
  String get createAccount => 'Create account';

  @override
  String get requiredField => 'This field is required.';

  @override
  String get invalidEmail => 'Enter a valid email address.';

  @override
  String get passwordRequired => 'Enter your password.';

  @override
  String get passwordTooShort => 'Password must be at least 6 characters.';

  @override
  String get passwordMismatch => 'Passwords do not match.';

  @override
  String get loginSuccess => 'Successfully signed in!';

  @override
  String get registerSuccess => 'Account created successfully!';

  @override
  String get authBadCredentials => 'Incorrect email or password.';

  @override
  String get authEmailUsed => 'This email address is already in use.';

  @override
  String get authWeakPassword => 'Password is too weak.';

  @override
  String get authDisabled => 'This account is disabled.';

  @override
  String get authTooMany => 'Too many attempts. Try again later.';

  @override
  String get authNetwork => 'Check your internet connection.';

  @override
  String get authPopupBlocked => 'Allow pop-ups in Chrome.';

  @override
  String get authMethodDisabled => 'This sign-in method is disabled.';

  @override
  String get authDifferentProvider => 'This account uses another sign-in method.';

  @override
  String get authUnauthorizedDomain => 'This domain is not authorized by Firebase.';

  @override
  String get firebaseError => 'Firebase error';

  @override
  String get genericFailure => 'An unexpected error occurred.';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String fridgeCount(int count) {
    return '$count ingredient(s) in my fridge';
  }

  @override
  String get chooseIngredient => 'Choose an ingredient';

  @override
  String get allIngredientsAdded => 'All ingredients are already in your fridge.';

  @override
  String addNamedIngredient(String name) {
    return 'Add $name';
  }

  @override
  String editNamedIngredient(String name) {
    return 'Edit $name';
  }

  @override
  String ingredientAdded(String name) {
    return '$name added to your fridge!';
  }

  @override
  String ingredientUpdated(String name) {
    return '$name updated!';
  }

  @override
  String ingredientDeleted(String name) {
    return '$name removed from your fridge.';
  }

  @override
  String get deleteIngredientTitle => 'Delete this ingredient?';

  @override
  String deleteIngredientQuestion(String name) {
    return 'Remove $name from the fridge?';
  }

  @override
  String get quantityPositive => 'Enter a positive quantity.';

  @override
  String get quantityMissing => 'Enter a quantity.';

  @override
  String get piece => 'Piece';

  @override
  String get gram => 'Gram (g)';

  @override
  String get milliliter => 'Milliliter (ml)';

  @override
  String piecesUnit(String count) {
    return '$count pieces';
  }

  @override
  String singlePieceUnit(String count) {
    return '$count piece';
  }

  @override
  String get fridgeLoadError => 'Failed to load Firebase data.';

  @override
  String get fridgeEmptyHint => 'Add your first ingredient.';

  @override
  String get operationFailure => 'Operation failed. Please try again.';

  @override
  String ingredientCount(int shown, int total) {
    return '$shown ingredient(s) shown out of $total';
  }

  @override
  String get noSearchResults => 'No ingredients found.';

  @override
  String get tryOtherSearch => 'Try another name or category.';

  @override
  String get catalogEmpty => 'The catalog is empty.';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get ingredientCatalog => 'My ingredients';

  @override
  String get availableAi => 'Marked available';

  @override
  String get missingIngredient => 'Missing ingredient';

  @override
  String get aiAvailabilityNotice => 'Availability reported by AI (check against your fridge).';

  @override
  String recipeCount(int count) {
    return '$count recipe(s) generated for your fridge';
  }

  @override
  String recipeIngredientCount(int count) {
    return '$count ingredients';
  }

  @override
  String get aiResultTitle => 'Your AI Chef has cooked for you!';

  @override
  String get noRecipesHint => 'Add ingredients and try again.';
}
