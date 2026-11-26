import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/constants/app_colors.dart';
import '../../../l10n/app_localizations.dart';

// Version reconstituée : le fichier RegisterScreen d'origine n'a pas été fourni.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();
  bool isLoading = false;
  bool hidePassword = true;
  bool hideConfirm = true;
  AppLocalizations get l => AppLocalizations.of(context)!;

  void message(String text, {bool success = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text),
      backgroundColor: success ? AppColors.primary : Colors.red,
      behavior: SnackBarBehavior.floating));
  }

  String? validateEmail(String? value) {
    final s = (value ?? '').trim();
    if (s.isEmpty) return l.requiredField;
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(s)) return l.invalidEmail;
    return null;
  }

  Future<void> registerUser() async {
    if (isLoading || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => isLoading = true);
    try {
      final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(), password: passwordController.text);
      await credential.user?.updateDisplayName(nameController.text.trim());
      if (mounted) message(l.registerSuccess, success: true);
      // AuthWrapper dans main.dart détecte la session et affiche Home.
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      final text = switch (e.code) {
        'email-already-in-use' => l.authEmailUsed,
        'weak-password' => l.authWeakPassword,
        'invalid-email' => l.invalidEmail,
        'network-request-failed' => l.authNetwork,
        'too-many-requests' => l.authTooMany,
        _ => '${l.firebaseError}: ${e.code}',
      };
      message(text);
    } catch (e) {
      debugPrint('Register error: $e');
      if (mounted) message(l.genericFailure);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    nameController.dispose(); emailController.dispose();
    passwordController.dispose(); confirmController.dispose(); super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final accent = dark ? theme.colorScheme.primary : AppColors.primary;
    final textColor = dark ? theme.colorScheme.onSurface : AppColors.textPrimary;
    final surface = dark ? theme.colorScheme.surface : Colors.white;
    InputDecoration decor(String text, IconData icon, {Widget? suffix}) => InputDecoration(
      labelText: text, prefixIcon: Icon(icon, color: accent), suffixIcon: suffix,
      filled: true, fillColor: surface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l.register, style: TextStyle(color: accent))),
      backgroundColor: dark ? theme.scaffoldBackgroundColor : AppColors.background,
      body: SafeArea(child: Center(child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420),
          child: Form(key: _formKey, autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Icon(Icons.restaurant_menu, size: 68, color: accent),
              const SizedBox(height: 12),
              Text(l.appName, textAlign: TextAlign.center,
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: accent)),
              const SizedBox(height: 12),
              Text(l.registerSubtitle, textAlign: TextAlign.center, style: TextStyle(color: textColor)),
              const SizedBox(height: 28),
              TextFormField(controller: nameController, textInputAction: TextInputAction.next,
                validator: (v) => (v == null || v.trim().isEmpty) ? l.requiredField : null,
                decoration: decor(l.fullName, Icons.person_outline)),
              const SizedBox(height: 16),
              TextFormField(controller: emailController, keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next, validator: validateEmail,
                decoration: decor(l.email, Icons.email_outlined)),
              const SizedBox(height: 16),
              TextFormField(controller: passwordController, obscureText: hidePassword,
                validator: (v) => (v == null || v.isEmpty) ? l.passwordRequired :
                  v.length < 6 ? l.passwordTooShort : null,
                decoration: decor(l.password, Icons.lock_outline,
                  suffix: IconButton(tooltip: hidePassword ? l.showPassword : l.hidePassword,
                    icon: Icon(hidePassword ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => hidePassword = !hidePassword)))),
              const SizedBox(height: 16),
              TextFormField(controller: confirmController, obscureText: hideConfirm,
                validator: (v) => (v == null || v.isEmpty) ? l.requiredField :
                  v != passwordController.text ? l.passwordMismatch : null,
                decoration: decor(l.confirmPassword, Icons.lock_reset_outlined,
                  suffix: IconButton(tooltip: hideConfirm ? l.showPassword : l.hidePassword,
                    icon: Icon(hideConfirm ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => hideConfirm = !hideConfirm)))),
              const SizedBox(height: 28),
              SizedBox(height: 55, child: ElevatedButton(onPressed: isLoading ? null : registerUser,
                child: isLoading ? const CircularProgressIndicator() : Text(l.createAccount,
                  style: const TextStyle(fontWeight: FontWeight.bold)))),
              const SizedBox(height: 20),
              Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center,
                children: [Text(l.alreadyAccount), TextButton(onPressed: isLoading ? null : () => Navigator.pop(context),
                  child: Text(l.login))]),
            ])))))),
    );
  }
}
