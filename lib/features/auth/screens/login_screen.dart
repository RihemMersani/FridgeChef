import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/constants/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool hidePassword = true;
  bool isLoading = false;
  String? loadingMethod;

  AppLocalizations get l => AppLocalizations.of(context)!;

  void showMessage(String message, {bool success = false}) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: success ? AppColors.primary : Colors.red,
      behavior: SnackBarBehavior.floating,
    ));
  }

  String? validateEmail(String? value) {
    final email = (value ?? '').trim();
    if (email.isEmpty) return l.requiredField;
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      return l.invalidEmail;
    }
    return null;
  }

  String? validatePassword(String? value) =>
      (value == null || value.isEmpty) ? l.passwordRequired : null;

  String firebaseMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email': return l.invalidEmail;
      case 'user-disabled': return l.authDisabled;
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found': return l.authBadCredentials;
      case 'too-many-requests': return l.authTooMany;
      case 'network-request-failed': return l.authNetwork;
      case 'popup-blocked': return l.authPopupBlocked;
      case 'operation-not-allowed': return l.authMethodDisabled;
      case 'account-exists-with-different-credential': return l.authDifferentProvider;
      case 'unauthorized-domain': return l.authUnauthorizedDomain;
      default: return '${l.firebaseError}: ${e.code}';
    }
  }

  Future<void> loginUser() async {
    if (isLoading) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() { isLoading = true; loadingMethod = 'email'; });
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(), password: passwordController.text,
      );
      if (mounted) showMessage(l.loginSuccess, success: true);
    } on FirebaseAuthException catch (e) {
      if (mounted) showMessage(firebaseMessage(e));
    } catch (e) {
      debugPrint('Login error: $e');
      if (mounted) showMessage(l.genericFailure);
    } finally {
      if (mounted) setState(() { isLoading = false; loadingMethod = null; });
    }
  }

  Future<void> loginWithGoogle() async {
    if (isLoading || !kIsWeb) return;
    FocusScope.of(context).unfocus();
    setState(() { isLoading = true; loadingMethod = 'google'; });
    try {
      final provider = GoogleAuthProvider();
      provider.setCustomParameters({'prompt': 'select_account'});
      await FirebaseAuth.instance.signInWithPopup(provider);
      if (mounted) showMessage(l.loginSuccess, success: true);
    } on FirebaseAuthException catch (e) {
      if (mounted && e.code != 'popup-closed-by-user' &&
          e.code != 'cancelled-popup-request') {
        showMessage(firebaseMessage(e));
      }
    } catch (e) {
      debugPrint('Google sign-in error: $e');
      if (mounted) showMessage(l.genericFailure);
    } finally {
      if (mounted) setState(() { isLoading = false; loadingMethod = null; });
    }
  }

  @override
  void dispose() {
    emailController.dispose(); passwordController.dispose(); super.dispose();
  }

  InputDecoration decoration(String label, IconData icon, Color surface, Color accent,
      {Widget? suffix}) => InputDecoration(
        labelText: label, prefixIcon: Icon(icon, color: accent), suffixIcon: suffix,
        filled: true, fillColor: surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: accent, width: 1.5)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Colors.red)),
      );

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final dark = t.brightness == Brightness.dark;
    final accent = dark ? t.colorScheme.primary : AppColors.primary;
    final text = dark ? t.colorScheme.onSurface : AppColors.textPrimary;
    final secondary = dark ? t.colorScheme.onSurfaceVariant : Colors.grey.shade600;
    final surface = dark ? t.colorScheme.surface : Colors.white;
    return Scaffold(
      backgroundColor: dark ? t.scaffoldBackgroundColor : AppColors.background,
      body: SafeArea(child: Center(child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420),
          child: Form(key: _formKey, autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Icon(Icons.restaurant_menu, size: 75, color: accent),
              const SizedBox(height: 16),
              Text(l.appName, textAlign: TextAlign.center,
                style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: accent)),
              const SizedBox(height: 8),
              Text(l.appTagline, textAlign: TextAlign.center, style: TextStyle(color: text)),
              const SizedBox(height: 42),
              Text(l.welcomeBack, style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold, color: text)),
              const SizedBox(height: 8),
              Text(l.loginSubtitle, style: TextStyle(color: secondary)),
              const SizedBox(height: 30),
              TextFormField(controller: emailController, keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next, autofillHints: const [AutofillHints.email],
                validator: validateEmail, decoration: decoration(l.email, Icons.email_outlined, surface, accent)),
              const SizedBox(height: 18),
              TextFormField(controller: passwordController, obscureText: hidePassword,
                textInputAction: TextInputAction.done, autofillHints: const [AutofillHints.password],
                validator: validatePassword, onFieldSubmitted: (_) { if (!isLoading) loginUser(); },
                decoration: decoration(l.password, Icons.lock_outline, surface, accent,
                  suffix: IconButton(tooltip: hidePassword ? l.showPassword : l.hidePassword,
                    icon: Icon(hidePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                    onPressed: () => setState(() => hidePassword = !hidePassword)))),
              const SizedBox(height: 30),
              SizedBox(height: 55, child: ElevatedButton(
                onPressed: isLoading ? null : loginUser,
                child: isLoading && loadingMethod == 'email'
                    ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(l.login, style: const TextStyle(fontWeight: FontWeight.bold)))),
              const SizedBox(height: 24),
              Row(children: [const Expanded(child: Divider()), Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16), child: Text(l.or, style: TextStyle(color: secondary))),
                const Expanded(child: Divider())]),
              const SizedBox(height: 24),
              SizedBox(height: 55, child: OutlinedButton(
                style: OutlinedButton.styleFrom(backgroundColor: surface,
                  foregroundColor: text, side: BorderSide(color: t.colorScheme.outlineVariant),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                onPressed: isLoading ? null : loginWithGoogle,
                child: isLoading && loadingMethod == 'google'
                    ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2))
                    : Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
                        const Text('G', style: TextStyle(fontSize: 24, color: Color(0xFF4285F4), fontWeight: FontWeight.bold)),
                        const SizedBox(width: 12), Flexible(child: Text(l.continueWithGoogle,
                          overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)))]))),
              const SizedBox(height: 24),
              Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, children: [
                Text(l.noAccount, style: TextStyle(color: text)),
                TextButton(onPressed: isLoading ? null : () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const RegisterScreen())),
                  child: Text(l.register, style: TextStyle(color: accent, fontWeight: FontWeight.bold))),
              ]),
            ])))))),
    );
  }
}
