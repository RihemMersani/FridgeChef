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
import 'core/widgets/app_page_transitions.dart';
import 'core/services/notification_service.dart';
import 'l10n/app_localizations.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/home/screens/home_screen.dart';
import 'features/fridge/screens/my_fridge_screen.dart';
import 'features/ingredients/screens/ingredients_screen.dart';
import 'features/recipes/models/generated_recipe.dart';
import 'features/recipes/screens/recipe_details_screen.dart';
import 'features/notifications/screens/notifications_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint('FridgeChef : Firebase initialisé.');

  // Fournisseur de débogage exclusivement en mode Web debug.
  if (kIsWeb && kDebugMode) {
    await FirebaseAppCheck.instance.activate(providerWeb: WebDebugProvider());
    debugPrint('FridgeChef : App Check Web Debug activé.');
  }

  final provider = AppProvider();
  await provider.loadTheme();
  await provider.loadLanguage();
  debugPrint('FridgeChef : thème chargé : ${provider.themeMode.name}');
  debugPrint('FridgeChef : langue chargée : ${provider.languageCode}');

  runApp(ChangeNotifierProvider<AppProvider>.value(
    value: provider,
    child: const FridgeChefApp(),
  ));
}

class AppRoutes {
  AppRoutes._();
  static const String home = '/home';
  static const String fridge = '/fridge';
  static const String ingredients = '/ingredients';
  static const String recipeDetails = '/recipe-details';
  static const String notifications = '/notifications';
}

class FridgeChefApp extends StatefulWidget {
  const FridgeChefApp({super.key});

  @override
  State<FridgeChefApp> createState() => _FridgeChefAppState();
}

class _FridgeChefAppState extends State<FridgeChefApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  final GlobalKey<ScaffoldMessengerState> _messengerKey = GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationService.instance.initialize(
        navigation: _navigatorKey,
        messenger: _messengerKey,
      );
    });
  }

  Route<dynamic> onGenerateAppRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.home:
        return AppPageTransitions.fadeSlide<void>(const AuthWrapper(), settings: settings);
      case AppRoutes.fridge:
        return AppPageTransitions.fadeSlide<void>(
          const AuthenticatedPage(child: MyFridgeScreen()), settings: settings);
      case AppRoutes.ingredients:
        return AppPageTransitions.fadeSlide<void>(
          const AuthenticatedPage(child: IngredientsScreen()), settings: settings);
      case AppRoutes.notifications:
        return AppPageTransitions.fadeSlide<void>(
          const AuthenticatedPage(child: NotificationsScreen()),
          settings: settings,
        );
      case AppRoutes.recipeDetails:
        final arguments = settings.arguments;
        if (arguments is! GeneratedRecipe) {
          return AppPageTransitions.fadeSlide<void>(const InvalidRoutePage(), settings: settings);
        }
        return AppPageTransitions.fadeSlide<void>(
          AuthenticatedPage(child: RecipeDetailsScreen(recipe: arguments)),
          settings: settings,
        );
      default:
        return AppPageTransitions.fadeSlide<void>(const InvalidRoutePage(), settings: settings);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    return MaterialApp(
      title: 'FridgeChef',
      debugShowCheckedModeBanner: false,
      navigatorKey: _navigatorKey,
      scaffoldMessengerKey: _messengerKey,
      theme: AppTheme.lightTheme,
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E7D32), brightness: Brightness.dark,
        ),
      ),
      themeMode: provider.themeMode,
      locale: provider.locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: const AuthWrapper(),
      onGenerateRoute: onGenerateAppRoute,
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: FirebaseAuth.instance.authStateChanges(),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (snapshot.hasError) {
        return const Scaffold(body: Center(child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('Une erreur est survenue lors de la vérification de votre session.',
              textAlign: TextAlign.center),
        )));
      }
      return snapshot.hasData ? const HomeScreen() : const LoginScreen();
    },
  );
}

class AuthenticatedPage extends StatelessWidget {
  final Widget child;
  const AuthenticatedPage({super.key, required this.child});

  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: FirebaseAuth.instance.authStateChanges(),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (snapshot.hasError) {
        return const Scaffold(body: Center(child: Text('Impossible de vérifier votre session.')));
      }
      return snapshot.hasData ? child : const LoginScreen();
    },
  );
}

class InvalidRoutePage extends StatelessWidget {
  const InvalidRoutePage({super.key});

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final message = switch (languageCode) {
      'en' => 'Page not found or invalid recipe.',
      'ar' => 'الصفحة غير موجودة أو بيانات الوصفة غير صالحة.',
      _ => 'Page introuvable ou recette invalide.',
    };
    return Scaffold(
      appBar: AppBar(title: const Text('FridgeChef')),
      body: Center(child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(message, textAlign: TextAlign.center),
      )),
    );
  }
}
