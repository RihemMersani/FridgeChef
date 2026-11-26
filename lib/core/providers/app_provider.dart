
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppProvider extends ChangeNotifier {
  // -----------------------------------
  // PRÉFÉRENCES
  // -----------------------------------

  static const String _themeKey = 'fridgechef_theme';

  // -----------------------------------
  // THÈME CLAIR / SOMBRE
  // -----------------------------------

  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;

  bool get isDarkMode => _themeMode == ThemeMode.dark;

  // Restaurer le thème enregistré au démarrage.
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

  // Changer et sauvegarder le thème.
  Future<void> toggleTheme() async {
    final newMode =
        isDarkMode ? ThemeMode.light : ThemeMode.dark;

    await setThemeMode(newMode);
  }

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

  // -----------------------------------
  // LANGUE
  // -----------------------------------

  Locale _locale = const Locale('fr');

  Locale get locale => _locale;

  void changeLanguage(String languageCode) {
    const supportedLanguages = ['fr', 'en', 'ar'];

    if (!supportedLanguages.contains(languageCode)) {
      return;
    }

    if (_locale.languageCode == languageCode) {
      return;
    }

    _locale = Locale(languageCode);

    notifyListeners();
  }

  // -----------------------------------
  // CHARGEMENT GLOBAL
  // -----------------------------------

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  void setLoading(bool value) {
    if (_isLoading == value) return;

    _isLoading = value;
    notifyListeners();
  }
}
