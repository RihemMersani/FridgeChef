
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppProvider extends ChangeNotifier {
  // ===================================
  // CLÉS DE SAUVEGARDE
  // ===================================

  static const String _themeKey = 'fridgechef_theme';
  static const String _languageKey = 'fridgechef_language';

  // ===================================
  // THÈME CLAIR / SOMBRE
  // ===================================

  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;

  bool get isDarkMode => _themeMode == ThemeMode.dark;

  // Restaurer le thème enregistré
  Future<void> loadTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final savedTheme = prefs.getString(_themeKey);

      if (savedTheme == 'dark') {
        _themeMode = ThemeMode.dark;
      } else {
        _themeMode = ThemeMode.light;
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Erreur chargement du thème : $e');
    }
  }

  // Changer le thème
  Future<void> toggleTheme() async {
    final newMode =
        isDarkMode ? ThemeMode.light : ThemeMode.dark;

    await setThemeMode(newMode);
  }

  // Appliquer et sauvegarder le thème
  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;

    _themeMode = mode;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        _themeKey,
        mode == ThemeMode.dark ? 'dark' : 'light',
      );
    } catch (e) {
      debugPrint('Erreur sauvegarde du thème : $e');
    }
  }

  // ===================================
  // LANGUES FR / EN / AR
  // ===================================

  Locale _locale = const Locale('fr');

  Locale get locale => _locale;

  String get languageCode => _locale.languageCode;

  // Restaurer la langue enregistrée
  Future<void> loadLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final savedLanguage =
          prefs.getString(_languageKey) ?? 'fr';

      const supportedLanguages = ['fr', 'en', 'ar'];

      if (supportedLanguages.contains(savedLanguage)) {
        _locale = Locale(savedLanguage);
      } else {
        _locale = const Locale('fr');
      }

      notifyListeners();

      debugPrint(
        'FridgeChef : langue chargée : $languageCode',
      );
    } catch (e) {
      debugPrint(
        'Erreur chargement de la langue : $e',
      );
    }
  }

  // Changer et sauvegarder la langue
  Future<void> changeLanguage(
    String newLanguageCode,
  ) async {
    const supportedLanguages = ['fr', 'en', 'ar'];

    if (!supportedLanguages.contains(newLanguageCode)) {
      debugPrint(
        'Langue non prise en charge : $newLanguageCode',
      );
      return;
    }

    if (_locale.languageCode == newLanguageCode) {
      return;
    }

    _locale = Locale(newLanguageCode);

    // Actualiser immédiatement MaterialApp
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        _languageKey,
        newLanguageCode,
      );

      debugPrint(
        'FridgeChef : langue sauvegardée : '
        '$newLanguageCode',
      );
    } catch (e) {
      debugPrint(
        'Erreur sauvegarde de la langue : $e',
      );
    }
  }

  // ===================================
  // CHARGEMENT GLOBAL
  // ===================================

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  void setLoading(bool value) {
    if (_isLoading == value) return;

    _isLoading = value;
    notifyListeners();
  }
}
