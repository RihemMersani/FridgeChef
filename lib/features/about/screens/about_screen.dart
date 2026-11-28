import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

/// Page indépendante « À propos », sans dépendance supplémentaire.
/// Les textes suivent la locale définie dans MaterialApp.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  String _tr(BuildContext context, String fr, String en, String ar) {
    return switch (Localizations.localeOf(context).languageCode) {
      'en' => en,
      'ar' => ar,
      _ => fr,
    };
  }

  Widget _feature(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required Color color,
  }) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    height: 1.5,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(BuildContext context, String title, List<Widget> children) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final colors = theme.colorScheme;
    return Card(
      color: dark ? colors.surface : Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: dark
            ? BorderSide(color: colors.outlineVariant)
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: dark ? colors.primary : AppColors.primary,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            ...children,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final accent = dark ? colors.primary : AppColors.primary;

    return Scaffold(
      backgroundColor:
          dark ? theme.scaffoldBackgroundColor : AppColors.background,
      appBar: AppBar(
        title: Text(
          _tr(context, 'À propos', 'About', 'حول التطبيق'),
          style: TextStyle(color: accent, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 36),
              children: [
                Center(
                  child: Container(
                    width: 92,
                    height: 92,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Icon(Icons.restaurant_menu, size: 52, color: accent),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'FridgeChef',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _tr(
                    context,
                    'Cuisinez avec ce que vous avez !',
                    'Cook with what you have!',
                    'اطبخ بما لديك!',
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 28),
                _section(
                  context,
                  _tr(context, 'Notre mission', 'Our mission', 'مهمتنا'),
                  [
                    Text(
                      _tr(
                        context,
                        'FridgeChef vous aide à utiliser les ingrédients déjà présents dans votre frigo pour découvrir des idées de repas, limiter le gaspillage et cuisiner plus simplement.',
                        'FridgeChef helps you use ingredients already in your fridge to discover meal ideas, reduce waste, and make cooking easier.',
                        'يساعدك FridgeChef على استخدام المكونات الموجودة في ثلاجتك لاكتشاف أفكار وجبات وتقليل هدر الطعام وتسهيل الطهي.',
                      ),
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 15,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _section(
                  context,
                  _tr(context, 'Fonctionnalités', 'Features', 'الميزات'),
                  [
                    _feature(
                      context,
                      icon: Icons.kitchen_outlined,
                      color: accent,
                      title: _tr(context, 'Mon Frigo', 'My Fridge', 'ثلاجتي'),
                      description: _tr(
                        context,
                        'Ajoutez, modifiez et retirez vos ingrédients.',
                        'Add, edit, and remove your ingredients.',
                        'أضف مكوناتك وعدّلها واحذفها.',
                      ),
                    ),
                    _feature(
                      context,
                      icon: Icons.auto_awesome,
                      color: accent,
                      title: _tr(context, 'Chef IA', 'AI Chef', 'الطاهي الذكي'),
                      description: _tr(
                        context,
                        'Générez des idées de recettes avec Gemini, à partir de votre frigo.',
                        'Generate recipe ideas with Gemini using your fridge contents.',
                        'أنشئ أفكار وصفات باستخدام Gemini انطلاقًا من محتويات ثلاجتك.',
                      ),
                    ),
                    _feature(
                      context,
                      icon: Icons.language_outlined,
                      color: accent,
                      title: _tr(context, 'Trois langues', 'Three languages', 'ثلاث لغات'),
                      description: _tr(
                        context,
                        'Français, anglais et arabe, avec prise en charge du RTL.',
                        'French, English, and Arabic, with RTL support.',
                        'الفرنسية والإنجليزية والعربية مع دعم اتجاه العرض من اليمين إلى اليسار.',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _section(
                  context,
                  _tr(context, 'Technologies', 'Technologies', 'التقنيات'),
                  [
                    _feature(
                      context,
                      icon: Icons.code,
                      color: accent,
                      title: 'Flutter',
                      description: _tr(
                        context,
                        'Interface Web responsive.',
                        'Responsive web interface.',
                        'واجهة ويب متجاوبة.',
                      ),
                    ),
                    _feature(
                      context,
                      icon: Icons.cloud_outlined,
                      color: accent,
                      title: 'Firebase',
                      description: _tr(
                        context,
                        'Authentification et stockage des données du frigo.',
                        'Authentication and fridge data storage.',
                        'المصادقة وتخزين بيانات الثلاجة.',
                      ),
                    ),
                    _feature(
                      context,
                      icon: Icons.psychology_outlined,
                      color: accent,
                      title: 'Gemini AI',
                      description: _tr(
                        context,
                        'Suggestions de recettes générées par intelligence artificielle.',
                        'AI-generated recipe suggestions.',
                        'اقتراحات وصفات تُنشئها تقنيات الذكاء الاصطناعي.',
                      ),
                    ),
                    _feature(
                      context,
                      icon: Icons.tune,
                      color: accent,
                      title: 'Provider · SharedPreferences',
                      description: _tr(
                        context,
                        'Gestion de l’état et sauvegarde des préférences.',
                        'State management and saved preferences.',
                        'إدارة الحالة وحفظ التفضيلات.',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _section(
                  context,
                  _tr(context, 'À savoir', 'Good to know', 'معلومات مهمة'),
                  [
                    Text(
                      _tr(
                        context,
                        'Les recettes sont proposées par une IA : vérifiez les ingrédients disponibles, les quantités, les allergies et les consignes de cuisson avant de cuisiner.',
                        'Recipes are suggested by AI: check ingredient availability, quantities, allergies, and cooking instructions before preparing food.',
                        'تقترح الوصفاتَ تقنيةُ ذكاء اصطناعي؛ تحقّق من توفر المكونات والكميات والحساسية وتعليمات الطهي قبل إعداد الطعام.',
                      ),
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  _tr(
                    context,
                    'Projet universitaire · Version de développement',
                    'University project · Development version',
                    'مشروع جامعي · نسخة قيد التطوير',
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back),
                    label: Text(_tr(context, 'Retour', 'Back', 'رجوع')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
