import 'package:flutter/material.dart';
import '../../../core/services/notification_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final service = NotificationService.instance;
  bool working = false;

  String tr(String fr, String en, String ar) {
    final language = Localizations.localeOf(context).languageCode;
    return language == 'en' ? en : language == 'ar' ? ar : fr;
  }

  Future<void> enable() async {
    setState(() => working = true);
    final status = await service.enableNotifications();
    if (!mounted) return;
    setState(() => working = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(status == 'enabled'
          ? tr('Notifications activées.', 'Notifications enabled.', 'تم تفعيل الإشعارات.')
          : tr('Activation impossible : $status. Vérifiez la configuration et Chrome.',
              'Activation failed: $status. Check configuration and Chrome.',
              'تعذر التفعيل: $status. تحقق من الإعدادات والمتصفح.'))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(tr('Notifications', 'Notifications', 'الإشعارات'))),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Icon(Icons.notifications_active_outlined,
                    size: 68, color: theme.colorScheme.primary),
                const SizedBox(height: 20),
                Text(
                  tr('Notifications FridgeChef', 'FridgeChef notifications', 'إشعارات FridgeChef'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                Text(
                  tr('Autorisez les notifications pour recevoir des messages même lorsque Chrome est en arrière-plan.',
                     'Allow notifications to receive messages when Chrome is in the background.',
                     'اسمح بالإشعارات لتلقي الرسائل عندما يكون المتصفح في الخلفية.'),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ListenableBuilder(
                  listenable: service,
                  builder: (context, _) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: Text(tr('État FCM', 'FCM status', 'حالة FCM')),
                      subtitle: Text(service.status),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: working ? null : enable,
                  icon: working
                      ? const SizedBox.square(
                          dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.notifications_outlined),
                  label: Text(tr('Activer les notifications',
                      'Enable notifications', 'تفعيل الإشعارات')),
                ),
                const SizedBox(height: 24),
                ListenableBuilder(
                  listenable: service,
                  builder: (context, _) => service.lastTitle == null
                      ? Text(tr('Aucune notification FCM reçue durant cette session.',
                          'No FCM notification received during this session.',
                          'لم يتم تلقي إشعارات خلال هذه الجلسة.'),
                          textAlign: TextAlign.center)
                      : Card(
                          child: ListTile(
                            leading: const Icon(Icons.notifications),
                            title: Text(service.lastTitle!),
                            subtitle: Text(service.lastBody ?? ''),
                          ),
                        ),
                ),
                const SizedBox(height: 16),
                Text(
                  tr('Pour tester un vrai push, envoyez un message depuis Firebase Console à votre jeton FCM. La génération de recettes crée aussi un événement Firestore, relayé en push uniquement si la Cloud Function fournie est déployée.',
                     'To test real push, send a message from Firebase Console to your FCM token. Recipe generation also creates a Firestore event; it becomes a push only when the provided Cloud Function is deployed.',
                     'لاختبار إشعار فعلي، أرسل رسالة من Firebase Console. كما تنشئ الوصفات حدثًا في Firestore لا يتحول إلى إشعار إلا بعد نشر Cloud Function.'),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
