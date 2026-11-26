
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/constants/app_colors.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController emailController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  bool hidePassword = true;
  bool isLoading = false;

  String? loadingMethod;

  // Afficher un message à l'utilisateur
  void showMessage(
    String message, {
    bool success = false,
  }) {
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);

    messenger.hideCurrentSnackBar();

    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            success ? AppColors.primary : Colors.red,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  // Vérification de l'adresse email
  String? validateEmail(String? value) {
    final email = value?.trim() ?? '';

    if (email.isEmpty) {
      return 'Veuillez saisir votre adresse e-mail.';
    }

    final emailRegex = RegExp(
      r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
    );

    if (!emailRegex.hasMatch(email)) {
      return 'Veuillez saisir une adresse e-mail valide.';
    }

    return null;
  }

  // Vérification du mot de passe
  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez saisir votre mot de passe.';
    }

    return null;
  }

  // Traduire les erreurs Firebase
  String firebaseErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Adresse e-mail invalide.';

      case 'user-disabled':
        return 'Ce compte a été désactivé.';

      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Adresse e-mail ou mot de passe incorrect.';

      case 'too-many-requests':
        return 'Trop de tentatives. Réessayez plus tard.';

      case 'network-request-failed':
        return 'Vérifiez votre connexion Internet.';

      case 'operation-not-allowed':
        return 'Cette méthode de connexion n’est pas activée '
            'dans Firebase.';

      case 'popup-blocked':
        return 'La fenêtre Google a été bloquée. '
            'Autorisez les pop-ups dans Chrome.';

      case 'popup-closed-by-user':
      case 'cancelled-popup-request':
        return 'La connexion Google a été annulée.';

      case 'account-exists-with-different-credential':
        return 'Un compte existe déjà avec cette adresse '
            'e-mail. Connectez-vous avec sa méthode initiale.';

      case 'unauthorized-domain':
        return 'Ce domaine n’est pas autorisé dans Firebase '
            'Authentication.';

      case 'internal-error':
        return 'Une erreur interne est survenue. '
            'Veuillez réessayer.';

      default:
        return 'Erreur Firebase : ${e.code}';
    }
  }

  // Connexion avec email et mot de passe
  Future<void> loginUser() async {
    if (isLoading) return;

    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
      loadingMethod = 'email';
    });

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      if (!mounted) return;

      showMessage(
        'Connexion réussie ! Bienvenue sur FridgeChef.',
        success: true,
      );

      // main.dart écoute authStateChanges()
      // et affiche automatiquement HomeScreen.
    } on FirebaseAuthException catch (e) {
      showMessage(firebaseErrorMessage(e));
    } catch (e) {
      debugPrint('Erreur connexion email : $e');

      showMessage(
        'Une erreur inattendue est survenue.',
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
          loadingMethod = null;
        });
      }
    }
  }

  // Connexion avec Google sur Flutter Web
  Future<void> loginWithGoogle() async {
    if (isLoading) return;

    if (!kIsWeb) {
      showMessage(
        'La connexion Google est actuellement '
        'configurée pour Flutter Web.',
      );
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      isLoading = true;
      loadingMethod = 'google';
    });

    try {
      final googleProvider = GoogleAuthProvider();

      googleProvider.setCustomParameters({
        'prompt': 'select_account',
      });

      final UserCredential credential =
          await FirebaseAuth.instance.signInWithPopup(
        googleProvider,
      );

      if (!mounted) return;

      if (credential.user != null) {
        showMessage(
          'Connexion Google réussie ! '
          'Bienvenue sur FridgeChef.',
          success: true,
        );
      }

      // main.dart gère automatiquement la navigation
      // en fonction de FirebaseAuth.authStateChanges().
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      if (e.code == 'popup-closed-by-user' ||
          e.code == 'cancelled-popup-request') {
        debugPrint('Connexion Google annulée.');
      } else {
        showMessage(firebaseErrorMessage(e));
      }
    } catch (e) {
      debugPrint('Erreur Google Sign-In : $e');

      showMessage(
        'Impossible de se connecter avec Google. '
        'Veuillez réessayer.',
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
          loadingMethod = null;
        });
      }
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // Style des champs de formulaire
  InputDecoration inputDecoration(
    String label,
    IconData icon, {
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(
        icon,
        color: AppColors.primary,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 18,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: AppColors.primary,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Colors.red,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Colors.red,
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 420,
              ),
              child: Form(
                key: _formKey,
                autovalidateMode:
                    AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.stretch,
                  children: [
                    // Logo FridgeChef
                    const Icon(
                      Icons.restaurant_menu,
                      size: 75,
                      color: AppColors.primary,
                    ),

                    const SizedBox(height: 16),

                    // Nom de l'application
                    const Text(
                      'FridgeChef',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Cuisinez avec ce que vous avez !',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 48),

                    const Text(
                      'Bon retour !',
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Connectez-vous pour découvrir '
                      'vos recettes.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Adresse email
                    TextFormField(
                      controller: emailController,
                      keyboardType:
                          TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [
                        AutofillHints.email,
                      ],
                      validator: validateEmail,
                      decoration: inputDecoration(
                        'Adresse e-mail',
                        Icons.email_outlined,
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Mot de passe
                    TextFormField(
                      controller: passwordController,
                      obscureText: hidePassword,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [
                        AutofillHints.password,
                      ],
                      validator: validatePassword,
                      onFieldSubmitted: (_) {
                        if (!isLoading) {
                          loginUser();
                        }
                      },
                      decoration: inputDecoration(
                        'Mot de passe',
                        Icons.lock_outline,
                        suffixIcon: IconButton(
                          tooltip: hidePassword
                              ? 'Afficher le mot de passe'
                              : 'Masquer le mot de passe',
                          icon: Icon(
                            hidePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                          onPressed: () {
                            setState(() {
                              hidePassword = !hidePassword;
                            });
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Connexion email / mot de passe
                    SizedBox(
                      height: 55,
                      child: ElevatedButton(
                        onPressed:
                            isLoading ? null : loginUser,
                        child: isLoading &&
                                loadingMethod == 'email'
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child:
                                    CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Se connecter',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Séparateur
                    Row(
                      children: [
                        Expanded(
                          child: Divider(
                            color: Colors.grey.shade300,
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16,
                          ),
                          child: Text(
                            'OU',
                            style: TextStyle(
                              color: Colors.grey,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Divider(
                            color: Colors.grey.shade300,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Bouton Google Sign-In
                    SizedBox(
                      height: 55,
                      child: OutlinedButton(
                        onPressed:
                            isLoading ? null : loginWithGoogle,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor:
                              AppColors.textPrimary,
                          side: BorderSide(
                            color: Colors.grey.shade300,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(16),
                          ),
                        ),
                        child: isLoading &&
                                loadingMethod == 'google'
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child:
                                    CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primary,
                                ),
                              )
                            : const Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                mainAxisSize:
                                    MainAxisSize.min,
                                children: [
                                  Text(
                                    'G',
                                    style: TextStyle(
                                      color: Color(0xFF4285F4),
                                      fontSize: 24,
                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Flexible(
                                    child: Text(
                                      'Continuer avec Google',
                                      overflow:
                                          TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight:
                                            FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Lien inscription
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment:
                          WrapCrossAlignment.center,
                      spacing: 4,
                      children: [
                        const Text(
                          'Pas encore de compte ?',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                          ),
                        ),
                        TextButton(
                          onPressed: isLoading
                              ? null
                              : () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const RegisterScreen(),
                                    ),
                                  );
                                },
                          child: const Text(
                            "S'inscrire",
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
