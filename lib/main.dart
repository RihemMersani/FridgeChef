
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_app_check/firebase_app_check.dart';

import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';

import 'core/theme/app_theme.dart';
import 'core/providers/app_provider.dart';

import 'l10n/app_localizations.dart';

import 'features/auth/screens/login_screen.dart';
import 'features/home/screens/home_screen.dart';

// =========================================
// INITIALISATION DE FRIDGECHEF
// =========================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialiser Firebase.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  debugPrint('FridgeChef : Firebase initialisé.');

  // 2. Activer App Check pour le développement Web.
  // Ne pas utiliser le fournisseur Debug en production.
  if (kIsWeb && kDebugMode) {
    await FirebaseAppCheck.instance.activate(
      providerWeb: WebDebugProvider(),
    );

    debugPrint(
      'FridgeChef : App Check Web Debug activé.',
    );
  }

  // 3. Initialiser Provider.
  final appProvider = AppProvider();

  // Restaurer le thème enregistré.
  await appProvider.loadTheme();

  // Restaurer la langue enregistrée.
  await appProvider.loadLanguage();

  debugPrint(
    'FridgeChef : thème chargé : '
    '${appProvider.themeMode.name}',
  );

  debugPrint(
    'FridgeChef : langue chargée : '
    '${appProvider.languageCode}',
  );

  // 4. Démarrer l'application.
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
      // INTERNATIONALISATION
      // -----------------------------------

      locale: appProvider.locale,

      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],

      supportedLocales: AppLocalizations.supportedLocales,

      // Flutter applique automatiquement le RTL
      // lorsque la locale active est l'arabe.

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
        // Chargement de la session.
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // Erreur de vérification de la session.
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

        // Utilisateur connecté.
        if (snapshot.hasData) {
          return const HomeScreen();
        }

        // Utilisateur non connecté.
        return const LoginScreen();
      },
    );
  }
}
