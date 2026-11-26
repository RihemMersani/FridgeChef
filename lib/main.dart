
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_app_check/firebase_app_check.dart';

import 'package:provider/provider.dart';

import 'firebase_options.dart';

import 'core/theme/app_theme.dart';
import 'core/providers/app_provider.dart';

import 'features/auth/screens/login_screen.dart';
import 'features/home/screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ---------------------------------------
  // 1. INITIALISER FIREBASE
  // ---------------------------------------

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  debugPrint('FridgeChef : Firebase initialisé.');

  // ---------------------------------------
  // 2. FIREBASE APP CHECK
  // ---------------------------------------

  // Fournisseur Debug uniquement pour
  // le développement Flutter Web sur localhost.

  if (kIsWeb && kDebugMode) {
    await FirebaseAppCheck.instance.activate(
      providerWeb: WebDebugProvider(),
    );

    debugPrint(
      'FridgeChef : App Check Web Debug activé.',
    );
  }

  // ---------------------------------------
  // 3. INITIALISER APP PROVIDER
  // ---------------------------------------

  final appProvider = AppProvider();

  // Restaurer le thème sauvegardé avant
  // d'afficher l'application.
  await appProvider.loadTheme();

  debugPrint(
    'FridgeChef : thème chargé : '
    '${appProvider.themeMode.name}',
  );

  // ---------------------------------------
  // 4. LANCER L'APPLICATION
  // ---------------------------------------

  runApp(
    ChangeNotifierProvider<AppProvider>.value(
      value: appProvider,
      child: const FridgeChefApp(),
    ),
  );
}

// =========================================
// APPLICATION PRINCIPALE
// =========================================

class FridgeChefApp extends StatelessWidget {
  const FridgeChefApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Écouter les modifications de AppProvider.
    final appProvider = context.watch<AppProvider>();

    return MaterialApp(
      title: 'FridgeChef',

      debugShowCheckedModeBanner: false,

      // -----------------------------------
      // THÈME CLAIR / SOMBRE
      // -----------------------------------

      theme: AppTheme.lightTheme,

      darkTheme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E7D32),
          brightness: Brightness.dark,
        ),
      ),

      themeMode: appProvider.themeMode,

      // -----------------------------------
      // LANGUE
      // -----------------------------------

      // Les traductions FR / EN / AR
      // et le support RTL seront ajoutés
      // dans une prochaine étape.
      locale: appProvider.locale,

      // -----------------------------------
      // AUTHENTIFICATION
      // -----------------------------------

      home: const AuthWrapper(),
    );
  }
}

// =========================================
// GESTION AUTOMATIQUE AUTHENTIFICATION
// =========================================

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // -----------------------------------
        // CHARGEMENT AUTHENTIFICATION
        // -----------------------------------

        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // -----------------------------------
        // ERREUR AUTHENTIFICATION
        // -----------------------------------

        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Une erreur est survenue lors '
                  'de la vérification de votre session.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }

        // -----------------------------------
        // UTILISATEUR CONNECTÉ
        // -----------------------------------

        if (snapshot.hasData) {
          return const HomeScreen();
        }

        // -----------------------------------
        // UTILISATEUR NON CONNECTÉ
        // -----------------------------------

        return const LoginScreen();
      },
    );
  }
}
