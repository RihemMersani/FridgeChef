import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// FCM Web : demande l'autorisation uniquement après un clic utilisateur.
/// Aucune clé serveur n'est stockée dans l'application Flutter.
class NotificationService extends ChangeNotifier {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const String webVapidKey = String.fromEnvironment(
    'FCM_WEB_VAPID_KEY',
    defaultValue: '',
  );

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  StreamSubscription<RemoteMessage>? _openedSubscription;
  StreamSubscription<String>? _tokenSubscription;
  StreamSubscription<User?>? _authSubscription;

  GlobalKey<NavigatorState>? navigatorKey;
  GlobalKey<ScaffoldMessengerState>? messengerKey;

  String status = 'not-configured';
  String? lastTitle;
  String? lastBody;
  bool _initialized = false;

  bool get isConfigured => webVapidKey.isNotEmpty;

  Future<void> initialize({
    required GlobalKey<NavigatorState> navigation,
    required GlobalKey<ScaffoldMessengerState> messenger,
  }) async {
    navigatorKey = navigation;
    messengerKey = messenger;
    if (_initialized) return;
    _initialized = true;

    if (!kIsWeb) {
      status = 'web-only';
      notifyListeners();
      return;
    }

    try {
      if (!await _messaging.isSupported()) {
        status = 'unsupported';
        notifyListeners();
        return;
      }

      status = isConfigured ? 'ready' : 'not-configured';
      notifyListeners();

      _foregroundSubscription = FirebaseMessaging.onMessage.listen((message) {
        lastTitle = message.notification?.title ?? 'FridgeChef';
        lastBody = message.notification?.body ?? '';
        notifyListeners();

        final snackbar = SnackBar(
          content: Text('$lastTitle${lastBody!.isEmpty ? '' : '\n$lastBody'}'),
          action: SnackBarAction(
            label: 'Ouvrir',
            onPressed: openNotifications,
          ),
        );
        messengerKey?.currentState?.showSnackBar(snackbar);
      });

      _openedSubscription = FirebaseMessaging.onMessageOpenedApp.listen((message) {
        _handleTap(message);
      });

      // Certaines implémentations Web ne proposent pas cet appel :
      // ne pas faire échouer toute l'initialisation pour autant.
      try {
        final initial = await _messaging.getInitialMessage();
        if (initial != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) => _handleTap(initial));
        }
      } catch (error) {
        debugPrint('FCM initial message indisponible sur ce navigateur: $error');
      }

      // onRegistered remplace onTokenRefresh (déprécié)
      _tokenSubscription = _messaging.onRegistered.listen((token) async {
        await _saveToken(token);
      });

      _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) async {
        if (user == null || !isConfigured) return;
        final settings = await _messaging.getNotificationSettings();
        if (settings.authorizationStatus == AuthorizationStatus.authorized) {
          try {
            // register() + onRegistered remplacent getToken() (déprécié)
            await _messaging.register(vapidKey: webVapidKey);
          } catch (error) {
            debugPrint('FCM mise à jour token: $error');
          }
        }
      });
    } catch (error) {
      status = 'error';
      debugPrint('FCM initialisation: $error');
      notifyListeners();
    }
  }

  Future<String> enableNotifications() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return status = 'sign-in-required';
    if (!kIsWeb || !await _messaging.isSupported()) {
      status = 'unsupported';
      notifyListeners();
      return status;
    }
    if (!isConfigured) {
      status = 'not-configured';
      notifyListeners();
      return status;
    }
    try {
      final permission = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      if (permission.authorizationStatus != AuthorizationStatus.authorized &&
          permission.authorizationStatus != AuthorizationStatus.provisional) {
        status = 'denied';
        notifyListeners();
        return status;
      }
      // register() + onRegistered remplacent getToken() (déprécié)
      await _messaging.register(vapidKey: webVapidKey);
      final token = await _messaging.onRegistered.first.timeout(
        const Duration(seconds: 10),
        onTimeout: () => '',
      );
      if (token.isEmpty) {
        status = 'no-token';
      } else {
        await _saveToken(token);
        status = 'enabled';
      }
    } catch (error) {
      debugPrint('FCM activation: $error');
      status = 'error';
    }
    notifyListeners();
    return status;
  }

  Future<void> _saveToken(String token) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    // Une inscription par navigateur dans cette version Web.
    // Pour plusieurs navigateurs, utiliser un identifiant d'installation stable.
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('fcmTokens')
        .doc('web')
        .set({
      'token': token,
      'platform': 'web',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Déclenche un événement sécurisé. Une Cloud Function facultative
  /// peut le convertir en un vrai push FCM côté serveur.
  Future<void> notifyRecipesGenerated(int recipeCount, String languageCode) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('notificationEvents')
          .add({
        'type': 'recipe_generated',
        'recipeCount': recipeCount,
        'languageCode': languageCode,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (error) {
      // Une éventuelle erreur de notification ne doit jamais empêcher
      // l'affichage des recettes Gemini.
      debugPrint('Notification de recette non enregistrée: $error');
    }
  }

  void _handleTap(RemoteMessage message) {
    // Pour les recettes, aucun objet GeneratedRecipe n'est disponible après
    // un redémarrage. On ouvre donc l'accueil/onglet plutôt que d'inventer
    // une recette ou de naviguer vers une route avec argument manquant.
    openNotifications();
  }

  void openNotifications() {
    final navigator = navigatorKey?.currentState;
    if (navigator == null || FirebaseAuth.instance.currentUser == null) return;
    navigator.pushNamed('/notifications');
  }

  @override
  void dispose() {
    _foregroundSubscription?.cancel();
    _openedSubscription?.cancel();
    _tokenSubscription?.cancel();
    _authSubscription?.cancel();
    super.dispose();
  }
}
