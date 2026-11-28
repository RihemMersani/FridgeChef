import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/providers/app_provider.dart';
import '../../../l10n/app_localizations.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const String portionsKey = 'fridgechef_recipe_portions';
  static const String dietKey = 'fridgechef_recipe_diet';

  bool loading = true;
  bool saving = false;
  int portions = 2;
  String diet = 'all';

  @override
  void initState() {
    super.initState();
    loadCookingPreferences();
  }

  Future<void> loadCookingPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      final savedPortions = prefs.getInt(portionsKey) ?? 2;
      final savedDiet = prefs.getString(dietKey) ?? 'all';
      setState(() {
        portions = savedPortions.clamp(1, 8);
        diet = const ['all', 'vegetarian', 'vegan'].contains(savedDiet)
            ? savedDiet
            : 'all';
        loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => loading = false);
      showMessage(t('Impossible de charger les préférences.',
          'Could not load preferences.', 'تعذر تحميل التفضيلات.'), error: true);
    }
  }

  Future<void> savePortions(int value) async {
    setState(() {
      portions = value;
      saving = true;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(portionsKey, value);
    } catch (_) {
      showMessage(t('Enregistrement impossible.', 'Could not save.',
          'تعذر الحفظ.'), error: true);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> saveDiet(String value) async {
    setState(() {
      diet = value;
      saving = true;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(dietKey, value);
    } catch (_) {
      showMessage(t('Enregistrement impossible.', 'Could not save.',
          'تعذر الحفظ.'), error: true);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  String t(String fr, String en, String ar) {
    switch (Localizations.localeOf(context).languageCode) {
      case 'en': return en;
      case 'ar': return ar;
      default: return fr;
    }
  }

  void showMessage(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message),
        backgroundColor: error ? Colors.red.shade700 : null),
    );
  }

  Future<void> editDisplayName() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final controller = TextEditingController(text: user.displayName ?? '');
    final formKey = GlobalKey<FormState>();
    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(t('Modifier mon nom', 'Edit display name', 'تعديل الاسم')),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            maxLength: 50,
            decoration: InputDecoration(labelText: t('Nom', 'Name', 'الاسم')),
            validator: (value) => (value ?? '').trim().isEmpty
                ? t('Saisissez un nom.', 'Enter a name.', 'أدخل اسمًا.')
                : null,
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext),
              child: Text(t('Annuler', 'Cancel', 'إلغاء'))),
          FilledButton(onPressed: () {
            if (formKey.currentState!.validate()) {
              Navigator.pop(dialogContext, controller.text.trim());
            }
          }, child: Text(t('Enregistrer', 'Save', 'حفظ'))),
        ],
      ),
    );
    // Do not dispose synchronously while the closing dialog animates.
    Future<void>.delayed(const Duration(milliseconds: 400), controller.dispose);
    if (newName == null || !mounted) return;
    try {
      await user.updateDisplayName(newName);
      await user.reload();
      if (!mounted) return;
      setState(() {});
      showMessage(t('Nom mis à jour.', 'Name updated.', 'تم تحديث الاسم.'));
    } on FirebaseAuthException catch (e) {
      showMessage('${t('Erreur Firebase', 'Firebase error', 'خطأ Firebase')}: ${e.code}',
          error: true);
    } catch (_) {
      showMessage(t('Impossible de modifier le nom.', 'Could not change name.',
          'تعذر تغيير الاسم.'), error: true);
    }
  }

  Future<void> resetPassword() async {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email;
    if (email == null || email.isEmpty) {
      showMessage(t('Aucune adresse e-mail associée à ce compte.',
          'No email address is linked to this account.',
          'لا يوجد بريد إلكتروني مرتبط بهذا الحساب.'), error: true);
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(t('Réinitialiser le mot de passe',
            'Reset password', 'إعادة تعيين كلمة المرور')),
        content: Text(t('Envoyer un e-mail de réinitialisation à $email ?',
            'Send a password reset email to $email?',
            'إرسال رابط إعادة تعيين كلمة المرور إلى $email؟')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(t('Annuler', 'Cancel', 'إلغاء'))),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(t('Envoyer', 'Send', 'إرسال'))),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      showMessage(t('Si cette adresse est éligible, un e-mail sera envoyé.',
          'If eligible, a reset email will be sent.',
          'إذا كان الحساب مؤهلاً، فسيُرسل بريد لإعادة التعيين.'));
    } on FirebaseAuthException catch (e) {
      showMessage('${t('Erreur Firebase', 'Firebase error', 'خطأ Firebase')}: ${e.code}',
          error: true);
    }
  }

  Future<void> logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(t('Se déconnecter ?', 'Sign out?', 'تسجيل الخروج؟')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(t('Annuler', 'Cancel', 'إلغاء'))),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(t('Déconnexion', 'Sign out', 'خروج'))),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      // Go back to the AuthWrapper page before signing out.
      Navigator.of(context).pop();
      await FirebaseAuth.instance.signOut();
    } catch (_) {
      if (!mounted) return;
      showMessage(t('Déconnexion impossible.', 'Could not sign out.',
          'تعذر تسجيل الخروج.'), error: true);
    }
  }

  void showInformation({required String title, required String body}) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: Text(body)),
        actions: [
          FilledButton(onPressed: () => Navigator.pop(dialogContext),
              child: Text(t('Fermer', 'Close', 'إغلاق'))),
        ],
      ),
    );
  }

  String dietLabel(String value) {
    switch (value) {
      case 'vegetarian': return t('Végétarien', 'Vegetarian', 'نباتي');
      case 'vegan': return t('Végan', 'Vegan', 'نباتي صرف');
      default: return t('Sans préférence', 'No preference', 'دون تفضيل');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<AppProvider>();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = provider.isDarkMode;
    final accent = dark ? scheme.primary : AppColors.primary;
    final background = dark ? theme.scaffoldBackgroundColor : AppColors.background;
    final surface = dark ? scheme.surface : Colors.white;
    final user = FirebaseAuth.instance.currentUser;
    final methods = user?.providerData.map((p) => p.providerId).toSet() ?? <String>{};
    final passwordAccount = methods.contains('password');

    Widget section(String title, List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
          child: Text(title, style: TextStyle(
            fontSize: 13, fontWeight: FontWeight.bold, color: accent)),
        ),
        Card(
          color: surface,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(children: children),
          ),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(title: Text(l10n.settings,
        style: TextStyle(color: accent, fontWeight: FontWeight.bold))),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 35),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(color: surface,
                    borderRadius: BorderRadius.circular(20)),
                  child: Row(children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: accent.withValues(alpha: .12),
                      child: Icon(Icons.person_outline, color: accent, size: 30),
                    ),
                    const SizedBox(width: 14),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user?.displayName?.isNotEmpty == true
                            ? user!.displayName! : 'Chef',
                          style: const TextStyle(fontWeight: FontWeight.bold,
                            fontSize: 18)),
                        const SizedBox(height: 4),
                        Text(user?.email ?? t('Aucun e-mail', 'No email', 'لا بريد إلكتروني'),
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: scheme.onSurfaceVariant)),
                      ],
                    )),
                    IconButton(
                      tooltip: t('Modifier mon nom', 'Edit name', 'تعديل الاسم'),
                      onPressed: editDisplayName,
                      icon: Icon(Icons.edit_outlined, color: accent),
                    ),
                  ]),
                ),

                section(t('Préférences', 'Preferences', 'التفضيلات'), [
                  ListTile(
                    leading: Icon(Icons.language_outlined, color: accent),
                    title: Text(l10n.language),
                  ),
                  RadioGroup<String>(
                    groupValue: provider.languageCode,
                    onChanged: (value) {
                      if (value != null) context.read<AppProvider>().changeLanguage(value);
                    },
                    child: const Column(children: [
                      RadioListTile<String>(title: Text('🇫🇷 Français'), value: 'fr'),
                      RadioListTile<String>(title: Text('🇬🇧 English'), value: 'en'),
                      RadioListTile<String>(title: Text('🇹🇳 العربية'), value: 'ar'),
                    ]),
                  ),
                  const Divider(height: 12),
                  SwitchListTile(
                    secondary: Icon(dark ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined, color: accent),
                    title: Text(dark ? l10n.darkMode : l10n.lightMode),
                    value: dark,
                    activeThumbColor: accent,
                    onChanged: (_) => context.read<AppProvider>().toggleTheme(),
                  ),
                ]),

                section(t('Mon expérience culinaire', 'My cooking preferences',
                    'تفضيلاتي في الطبخ'), [
                  ListTile(
                    leading: Icon(Icons.restaurant_menu, color: accent),
                    title: Text(t('Régime alimentaire', 'Dietary preference',
                        'النظام الغذائي')),
                    subtitle: Text(dietLabel(diet)),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: DropdownButtonFormField<String>(
                      key: ValueKey(diet),
                      initialValue: diet,
                      decoration: InputDecoration(
                        labelText: t('Type de recettes', 'Recipe type', 'نوع الوصفات'),
                        border: const OutlineInputBorder()),
                      items: const ['all', 'vegetarian', 'vegan']
                          .map((value) => DropdownMenuItem(
                            value: value, child: Text(dietLabel(value)))).toList(),
                      onChanged: loading || saving ? null : (value) {
                        if (value != null) saveDiet(value);
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    leading: Icon(Icons.people_outline, color: accent),
                    title: Text(t('Nombre de personnes', 'Number of servings',
                        'عدد الأشخاص')),
                    subtitle: Text(t('Appliqué aux prochaines recettes Gemini',
                        'Applied to future Gemini recipes',
                        'يُطبق على وصفات Gemini القادمة')),
                    trailing: Text('$portions', style: TextStyle(
                        color: accent, fontWeight: FontWeight.bold, fontSize: 18)),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: DropdownButtonFormField<int>(
                      key: ValueKey('portions-$portions'),
                      initialValue: portions,
                      decoration: InputDecoration(
                        labelText: t('Portions', 'Servings', 'الحصص'),
                        border: const OutlineInputBorder()),
                      items: List.generate(8, (index) => index + 1)
                          .map((value) => DropdownMenuItem(
                            value: value, child: Text('$value'))).toList(),
                      onChanged: loading || saving ? null : (value) {
                        if (value != null) savePortions(value);
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (loading || saving)
                    const Padding(padding: EdgeInsets.all(12),
                      child: LinearProgressIndicator()),
                ]),

                section(t('Sécurité du compte', 'Account security', 'أمان الحساب'), [
                  ListTile(
                    leading: Icon(Icons.lock_reset_outlined, color: accent),
                    title: Text(t('Réinitialiser le mot de passe',
                        'Reset password', 'إعادة تعيين كلمة المرور')),
                    subtitle: Text(passwordAccount
                        ? t('Recevoir un lien par e-mail',
                            'Receive a reset link by email',
                            'الحصول على رابط عبر البريد')
                        : t('Réservé aux comptes avec mot de passe',
                            'For password accounts only',
                            'للحسابات التي تستخدم كلمة مرور فقط')),
                    enabled: passwordAccount,
                    onTap: passwordAccount ? resetPassword : null,
                    trailing: const Icon(Icons.chevron_right),
                  ),
                  ListTile(
                    leading: Icon(Icons.shield_outlined, color: accent),
                    title: Text(t('Confidentialité', 'Privacy', 'الخصوصية')),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => showInformation(
                      title: t('Confidentialité', 'Privacy', 'الخصوصية'),
                      body: t(
                        'FridgeChef utilise Firebase pour votre connexion et vos ingrédients, '
                        'et Gemini pour proposer des recettes. Les ingrédients envoyés à '
                        'Gemini servent à générer vos suggestions. Vérifiez les règles de '
                        'sécurité Firebase et votre politique de confidentialité avant toute publication.',
                        'FridgeChef uses Firebase for sign-in and ingredients, and Gemini '
                        'for recipe suggestions. Your ingredient list is sent to Gemini '
                        'for generation. Review Firebase security rules and publish an '
                        'appropriate privacy policy before release.',
                        'يستخدم FridgeChef خدمة Firebase لتسجيل الدخول والمكونات، '
                        'وخدمة Gemini لاقتراح الوصفات. تُرسل قائمة المكونات إلى Gemini '
                        'لإنشاء الوصفات. راجع قواعد أمان Firebase وسياسة الخصوصية قبل النشر.'),
                    ),
                  ),
                ]),

                section(t('Aide et application', 'Help and app',
                    'المساعدة والتطبيق'), [
                  ListTile(
                    leading: Icon(Icons.help_outline, color: accent),
                    title: Text(t('Aide et assistance', 'Help and support',
                        'المساعدة والدعم')),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => showInformation(
                      title: t('Aide FridgeChef', 'FridgeChef help',
                          'مساعدة FridgeChef'),
                      body: t(
                        '1. Ajoutez vos ingrédients dans Mon Frigo.\n'
                        '2. Choisissez votre langue et vos préférences ici.\n'
                        '3. Depuis Accueil, générez des recettes avec Gemini.\n'
                        '4. La disponibilité des ingrédients indiquée par Gemini '
                        'doit être vérifiée avec votre frigo.',
                        '1. Add ingredients to My Fridge.\n'
                        '2. Choose your language and preferences here.\n'
                        '3. Generate Gemini recipes from Home.\n'
                        '4. Verify Gemini ingredient availability against your fridge.',
                        '1. أضف المكونات إلى ثلاجتي.\n'
                        '2. اختر اللغة والتفضيلات من هنا.\n'
                        '3. أنشئ الوصفات باستخدام Gemini من الرئيسية.\n'
                        '4. تحقق من توفر المكونات في الثلاجة بنفسك.'),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.info_outline, color: accent),
                    title: Text(t('À propos', 'About', 'حول التطبيق')),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => showInformation(
                      title: 'FridgeChef',
                      body: t(
                        'FridgeChef est une application de cuisine intelligente '
                        'avec Firebase et Gemini AI. Interface en français, anglais et arabe.',
                        'FridgeChef is a smart cooking app using Firebase and Gemini AI. '
                        'Available in French, English and Arabic.',
                        'FridgeChef تطبيق طبخ ذكي يستخدم Firebase وGemini AI، '
                        'ومتاح بالفرنسية والإنجليزية والعربية.'),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.notifications_outlined, color: accent),
                    title: Text(t('Notifications', 'Notifications', 'الإشعارات')),
                    subtitle: Text(t('Intégration prévue ultérieurement',
                        'Integration planned for a later stage',
                        'سيتم دمجها لاحقًا')),
                    enabled: false,
                  ),
                ]),

                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: logout,
                  icon: const Icon(Icons.logout, color: Colors.red),
                  label: Text(l10n.logout,
                    style: const TextStyle(color: Colors.red)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
                const SizedBox(height: 18),
                Center(child: Text('FridgeChef',
                  style: TextStyle(color: scheme.onSurfaceVariant))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
