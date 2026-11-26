import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'FridgeChef'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Cook with what you have!'**
  String get appTagline;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back!'**
  String get welcomeBack;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to discover your recipes.'**
  String get loginSubtitle;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get login;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get or;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get noAccount;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get register;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get logout;

  /// No description provided for @welcomeChef.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}!'**
  String welcomeChef(String name);

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to your smart kitchen.'**
  String get homeSubtitle;

  /// No description provided for @myFridge.
  ///
  /// In en, this message translates to:
  /// **'My Fridge'**
  String get myFridge;

  /// No description provided for @fridgeDescription.
  ///
  /// In en, this message translates to:
  /// **'Manage your ingredients and discover what you can cook.'**
  String get fridgeDescription;

  /// No description provided for @openFridge.
  ///
  /// In en, this message translates to:
  /// **'Open my fridge'**
  String get openFridge;

  /// No description provided for @ingredients.
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get ingredients;

  /// No description provided for @viewIngredients.
  ///
  /// In en, this message translates to:
  /// **'Browse ingredients'**
  String get viewIngredients;

  /// No description provided for @searchIngredient.
  ///
  /// In en, this message translates to:
  /// **'Search for an ingredient...'**
  String get searchIngredient;

  /// No description provided for @addIngredient.
  ///
  /// In en, this message translates to:
  /// **'Add an ingredient'**
  String get addIngredient;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @aiChef.
  ///
  /// In en, this message translates to:
  /// **'Your AI Chef'**
  String get aiChef;

  /// No description provided for @aiDescription.
  ///
  /// In en, this message translates to:
  /// **'Gemini analyzes your fridge and suggests personalized recipes.'**
  String get aiDescription;

  /// No description provided for @generateRecipes.
  ///
  /// In en, this message translates to:
  /// **'Generate recipes with AI'**
  String get generateRecipes;

  /// No description provided for @generating.
  ///
  /// In en, this message translates to:
  /// **'Generating...'**
  String get generating;

  /// No description provided for @aiRecipes.
  ///
  /// In en, this message translates to:
  /// **'My AI Recipes'**
  String get aiRecipes;

  /// No description provided for @viewRecipe.
  ///
  /// In en, this message translates to:
  /// **'View recipe'**
  String get viewRecipe;

  /// No description provided for @requiredIngredients.
  ///
  /// In en, this message translates to:
  /// **'Required ingredients'**
  String get requiredIngredients;

  /// No description provided for @preparation.
  ///
  /// In en, this message translates to:
  /// **'Preparation'**
  String get preparation;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get finish;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @lightMode.
  ///
  /// In en, this message translates to:
  /// **'Light mode'**
  String get lightMode;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get darkMode;

  /// No description provided for @noIngredients.
  ///
  /// In en, this message translates to:
  /// **'No ingredients found.'**
  String get noIngredients;

  /// No description provided for @emptyFridge.
  ///
  /// In en, this message translates to:
  /// **'Your fridge is empty!'**
  String get emptyFridge;

  /// No description provided for @noRecipes.
  ///
  /// In en, this message translates to:
  /// **'No recipes generated.'**
  String get noRecipes;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'An error occurred.'**
  String get error;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @alreadyAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyAccount;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account to get started.'**
  String get registerSubtitle;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get requiredField;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get invalidEmail;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get passwordRequired;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters.'**
  String get passwordTooShort;

  /// No description provided for @passwordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordMismatch;

  /// No description provided for @loginSuccess.
  ///
  /// In en, this message translates to:
  /// **'Successfully signed in!'**
  String get loginSuccess;

  /// No description provided for @registerSuccess.
  ///
  /// In en, this message translates to:
  /// **'Account created successfully!'**
  String get registerSuccess;

  /// No description provided for @authBadCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get authBadCredentials;

  /// No description provided for @authEmailUsed.
  ///
  /// In en, this message translates to:
  /// **'This email address is already in use.'**
  String get authEmailUsed;

  /// No description provided for @authWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password is too weak.'**
  String get authWeakPassword;

  /// No description provided for @authDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account is disabled.'**
  String get authDisabled;

  /// No description provided for @authTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again later.'**
  String get authTooMany;

  /// No description provided for @authNetwork.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection.'**
  String get authNetwork;

  /// No description provided for @authPopupBlocked.
  ///
  /// In en, this message translates to:
  /// **'Allow pop-ups in Chrome.'**
  String get authPopupBlocked;

  /// No description provided for @authMethodDisabled.
  ///
  /// In en, this message translates to:
  /// **'This sign-in method is disabled.'**
  String get authMethodDisabled;

  /// No description provided for @authDifferentProvider.
  ///
  /// In en, this message translates to:
  /// **'This account uses another sign-in method.'**
  String get authDifferentProvider;

  /// No description provided for @authUnauthorizedDomain.
  ///
  /// In en, this message translates to:
  /// **'This domain is not authorized by Firebase.'**
  String get authUnauthorizedDomain;

  /// No description provided for @firebaseError.
  ///
  /// In en, this message translates to:
  /// **'Firebase error'**
  String get firebaseError;

  /// No description provided for @genericFailure.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred.'**
  String get genericFailure;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @fridgeCount.
  ///
  /// In en, this message translates to:
  /// **'{count} ingredient(s) in my fridge'**
  String fridgeCount(int count);

  /// No description provided for @chooseIngredient.
  ///
  /// In en, this message translates to:
  /// **'Choose an ingredient'**
  String get chooseIngredient;

  /// No description provided for @allIngredientsAdded.
  ///
  /// In en, this message translates to:
  /// **'All ingredients are already in your fridge.'**
  String get allIngredientsAdded;

  /// No description provided for @addNamedIngredient.
  ///
  /// In en, this message translates to:
  /// **'Add {name}'**
  String addNamedIngredient(String name);

  /// No description provided for @editNamedIngredient.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String editNamedIngredient(String name);

  /// No description provided for @ingredientAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} added to your fridge!'**
  String ingredientAdded(String name);

  /// No description provided for @ingredientUpdated.
  ///
  /// In en, this message translates to:
  /// **'{name} updated!'**
  String ingredientUpdated(String name);

  /// No description provided for @ingredientDeleted.
  ///
  /// In en, this message translates to:
  /// **'{name} removed from your fridge.'**
  String ingredientDeleted(String name);

  /// No description provided for @deleteIngredientTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this ingredient?'**
  String get deleteIngredientTitle;

  /// No description provided for @deleteIngredientQuestion.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from the fridge?'**
  String deleteIngredientQuestion(String name);

  /// No description provided for @quantityPositive.
  ///
  /// In en, this message translates to:
  /// **'Enter a positive quantity.'**
  String get quantityPositive;

  /// No description provided for @quantityMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity.'**
  String get quantityMissing;

  /// No description provided for @piece.
  ///
  /// In en, this message translates to:
  /// **'Piece'**
  String get piece;

  /// No description provided for @gram.
  ///
  /// In en, this message translates to:
  /// **'Gram (g)'**
  String get gram;

  /// No description provided for @milliliter.
  ///
  /// In en, this message translates to:
  /// **'Milliliter (ml)'**
  String get milliliter;

  /// No description provided for @piecesUnit.
  ///
  /// In en, this message translates to:
  /// **'{count} pieces'**
  String piecesUnit(String count);

  /// No description provided for @singlePieceUnit.
  ///
  /// In en, this message translates to:
  /// **'{count} piece'**
  String singlePieceUnit(String count);

  /// No description provided for @fridgeLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load Firebase data.'**
  String get fridgeLoadError;

  /// No description provided for @fridgeEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Add your first ingredient.'**
  String get fridgeEmptyHint;

  /// No description provided for @operationFailure.
  ///
  /// In en, this message translates to:
  /// **'Operation failed. Please try again.'**
  String get operationFailure;

  /// No description provided for @ingredientCount.
  ///
  /// In en, this message translates to:
  /// **'{shown} ingredient(s) shown out of {total}'**
  String ingredientCount(int shown, int total);

  /// No description provided for @noSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No ingredients found.'**
  String get noSearchResults;

  /// No description provided for @tryOtherSearch.
  ///
  /// In en, this message translates to:
  /// **'Try another name or category.'**
  String get tryOtherSearch;

  /// No description provided for @catalogEmpty.
  ///
  /// In en, this message translates to:
  /// **'The catalog is empty.'**
  String get catalogEmpty;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @ingredientCatalog.
  ///
  /// In en, this message translates to:
  /// **'My ingredients'**
  String get ingredientCatalog;

  /// No description provided for @availableAi.
  ///
  /// In en, this message translates to:
  /// **'Marked available'**
  String get availableAi;

  /// No description provided for @missingIngredient.
  ///
  /// In en, this message translates to:
  /// **'Missing ingredient'**
  String get missingIngredient;

  /// No description provided for @aiAvailabilityNotice.
  ///
  /// In en, this message translates to:
  /// **'Availability reported by AI (check against your fridge).'**
  String get aiAvailabilityNotice;

  /// No description provided for @recipeCount.
  ///
  /// In en, this message translates to:
  /// **'{count} recipe(s) generated for your fridge'**
  String recipeCount(int count);

  /// No description provided for @recipeIngredientCount.
  ///
  /// In en, this message translates to:
  /// **'{count} ingredients'**
  String recipeIngredientCount(int count);

  /// No description provided for @aiResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Your AI Chef has cooked for you!'**
  String get aiResultTitle;

  /// No description provided for @noRecipesHint.
  ///
  /// In en, this message translates to:
  /// **'Add ingredients and try again.'**
  String get noRecipesHint;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar': return AppLocalizationsAr();
    case 'en': return AppLocalizationsEn();
    case 'fr': return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
