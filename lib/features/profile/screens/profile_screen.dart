import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';

import '../../../core/constants/app_colors.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _saving = false;
  Uint8List? _previewBytes;
  String? _uploadedPhotoUrl;

  String? _imageType(Uint8List data) {
    if (data.length >= 3 && data[0] == 0xFF && data[1] == 0xD8 && data[2] == 0xFF) return 'image/jpeg';
    if (data.length >= 8 && data[0] == 0x89 && data[1] == 0x50 && data[2] == 0x4E && data[3] == 0x47) return 'image/png';
    if (data.length >= 12 && String.fromCharCodes(data.sublist(0, 4)) == 'RIFF' && String.fromCharCodes(data.sublist(8, 12)) == 'WEBP') return 'image/webp';
    return null;
  }

  Future<void> _pickAndUploadPhoto(User user) async {
    if (_saving) return;
    try {
      final selected = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );
      if (selected == null) return;
      final bytes = await selected.readAsBytes();
      if (!mounted) return;
      if (bytes.isEmpty || bytes.length > 5 * 1024 * 1024) {
        _message(_tr('Image vide ou trop volumineuse (maximum 5 Mo).', 'Empty or oversized image (5 MB maximum).', 'الصورة فارغة أو كبيرة جدًا (الحد 5 ميغابايت).'), error: true);
        return;
      }
      final contentType = _imageType(bytes);
      if (contentType == null) {
        _message(_tr('Choisissez une image JPEG, PNG ou WebP.', 'Choose a JPEG, PNG or WebP image.', 'اختر صورة JPEG أو PNG أو WebP.'), error: true);
        return;
      }
      setState(() => _saving = true);
      final reference = FirebaseStorage.instance.ref().child('profile_photos/${user.uid}/avatar');
      await reference.putData(bytes, SettableMetadata(contentType: contentType));
      final url = await reference.getDownloadURL();
      // A new query parameter bypasses stale browser avatar caches.
      final refreshedUrl = '$url${url.contains('?') ? '&' : '?'}v=${DateTime.now().millisecondsSinceEpoch}';
      await user.updatePhotoURL(refreshedUrl);
      await user.reload();
      if (!mounted) return;
      setState(() {
        _previewBytes = bytes;
        _uploadedPhotoUrl = refreshedUrl;
      });
      _message(_tr('Photo de profil enregistrée.', 'Profile photo saved.', 'تم حفظ صورة الملف الشخصي.'));
    } on FirebaseException catch (e) {
      if (!mounted) return;
      _message('${_tr('Envoi impossible', 'Upload failed', 'تعذر رفع الصورة')} : ${e.code}', error: true);
    } catch (e) {
      if (!mounted) return;
      debugPrint('Photo de profil : $e');
      _message(_tr('Impossible de charger la photo.', 'Unable to upload the photo.', 'تعذر تحميل الصورة.'), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _tr(String fr, String en, String ar) {
    switch (Localizations.localeOf(context).languageCode) {
      case 'en':
        return en;
      case 'ar':
        return ar;
      default:
        return fr;
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '—';
    final local = date.toLocal();
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(local.day)}/${two(local.month)}/${local.year}';
  }

  String _providers(User user) {
    final providers = user.providerData.map((e) => e.providerId).toSet();
    final values = <String>[];
    if (providers.contains('google.com')) values.add('Google');
    if (providers.contains('password')) {
      values.add(_tr('E-mail / mot de passe', 'Email / password', 'البريد الإلكتروني وكلمة المرور'));
    }
    if (values.isEmpty) {
      return user.isAnonymous
          ? _tr('Anonyme', 'Anonymous', 'مجهول')
          : _tr('Autre méthode', 'Other method', 'طريقة أخرى');
    }
    return values.join(' • ');
  }

  void _message(String text, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(text),
        backgroundColor: error ? Colors.red.shade700 : null,
      ));
  }

  Future<void> _editName(User user) async {
    final controller = TextEditingController(text: user.displayName ?? '');
    final formKey = GlobalKey<FormState>();
    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_tr('Modifier le nom', 'Edit name', 'تعديل الاسم')),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            maxLength: 50,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: _tr('Nom affiché', 'Display name', 'الاسم المعروض'),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return _tr('Le nom est obligatoire.', 'Name is required.', 'الاسم مطلوب.');
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(_tr('Annuler', 'Cancel', 'إلغاء')),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, controller.text.trim());
              }
            },
            child: Text(_tr('Enregistrer', 'Save', 'حفظ')),
          ),
        ],
      ),
    );
    // The dialog owns its text field until it is dismissed.
    // Do not dispose its controller synchronously during the pop transition.
    // The controller is short-lived and will be collected with the dialog.
    if (newName == null || !mounted || newName == user.displayName) return;

    setState(() => _saving = true);
    try {
      await user.updateDisplayName(newName);
      await user.reload();
      if (!mounted) return;
      setState(() {});
      _message(_tr('Nom mis à jour.', 'Name updated.', 'تم تحديث الاسم.'));
    } on FirebaseAuthException catch (e) {
      _message('${_tr('Modification impossible', 'Update failed', 'تعذر التعديل')} : ${e.code}', error: true);
    } catch (_) {
      _message(_tr('Modification impossible.', 'Update failed.', 'تعذر التعديل.'), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _infoRow(IconData icon, String label, String value, Color accent) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accent, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13)),
                const SizedBox(height: 4),
                SelectableText(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final accent = dark ? theme.colorScheme.primary : AppColors.primary;
    final background = dark ? theme.scaffoldBackgroundColor : AppColors.background;
    final cardColor = dark ? theme.colorScheme.surface : Colors.white;
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: Text(
          _tr('Mon profil', 'My profile', 'ملفي الشخصي'),
          style: TextStyle(color: accent, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: user == null
            ? Center(child: Text(_tr('Aucune session active.', 'No active session.', 'لا توجد جلسة نشطة.')))
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: ListView(
                    padding: const EdgeInsets.all(22),
                    children: [
                      const SizedBox(height: 16),
                      Center(
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            CircleAvatar(
                              radius: 52,
                              backgroundColor: accent.withValues(alpha: 0.12),
                              backgroundImage: _previewBytes != null
                                  ? MemoryImage(_previewBytes!)
                                  : ((_uploadedPhotoUrl ?? user.photoURL)?.isNotEmpty == true
                                      ? NetworkImage((_uploadedPhotoUrl ?? user.photoURL)!)
                                      : null),
                              child: _previewBytes == null &&
                                      (_uploadedPhotoUrl ?? user.photoURL)?.isNotEmpty != true
                                  ? Icon(Icons.person_outline, color: accent, size: 54)
                                  : null,
                            ),
                            PositionedDirectional(
                              end: -6,
                              bottom: -6,
                              child: Material(
                                color: accent,
                                shape: const CircleBorder(),
                                child: IconButton(
                                  tooltip: _tr('Choisir une photo', 'Choose photo', 'اختيار صورة'),
                                  onPressed: _saving ? null : () => _pickAndUploadPhoto(user),
                                  icon: const Icon(Icons.camera_alt_outlined, color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 15),
                      Center(
                        child: OutlinedButton.icon(
                          onPressed: _saving ? null : () => _pickAndUploadPhoto(user),
                          icon: _saving
                              ? const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.add_a_photo_outlined),
                          label: Text(_tr('Ajouter / changer ma photo', 'Add / change my photo', 'إضافة / تغيير صورتي')),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _tr('JPEG, PNG ou WebP · maximum 5 Mo', 'JPEG, PNG or WebP · max 5 MB', 'JPEG أو PNG أو WebP · حتى 5 ميغابايت'),
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        user.displayName?.trim().isNotEmpty == true
                            ? user.displayName!.trim()
                            : _tr('Chef', 'Chef', 'طاهٍ'),
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        user.email ?? '—',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 20),
                      Center(
                        child: FilledButton.icon(
                          onPressed: _saving ? null : () => _editName(user),
                          icon: _saving
                              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.edit_outlined),
                          label: Text(_tr('Modifier mon nom', 'Edit my name', 'تعديل اسمي')),
                        ),
                      ),
                      const SizedBox(height: 25),
                      Card(
                        color: cardColor,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        child: Padding(
                          padding: const EdgeInsets.all(22),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                _tr('Informations du compte', 'Account information', 'معلومات الحساب'),
                                style: TextStyle(fontSize: 19, color: accent, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 16),
                              _infoRow(Icons.email_outlined, _tr('E-mail', 'Email', 'البريد الإلكتروني'), user.email ?? '—', accent),
                              const Divider(),
                              _infoRow(Icons.login_outlined, _tr('Méthode de connexion', 'Sign-in method', 'طريقة تسجيل الدخول'), _providers(user), accent),
                              const Divider(),
                              _infoRow(
                                user.emailVerified ? Icons.verified_outlined : Icons.info_outline,
                                _tr('Vérification de l’e-mail', 'Email verification', 'التحقق من البريد'),
                                user.emailVerified
                                    ? _tr('Vérifié', 'Verified', 'تم التحقق')
                                    : _tr('Non vérifié', 'Not verified', 'لم يتم التحقق'),
                                accent,
                              ),
                              const Divider(),
                              _infoRow(Icons.calendar_today_outlined, _tr('Compte créé le', 'Account created on', 'تاريخ إنشاء الحساب'), _formatDate(user.metadata.creationTime), accent),
                              const Divider(),
                              _infoRow(Icons.history_outlined, _tr('Dernière connexion', 'Last sign-in', 'آخر تسجيل دخول'), _formatDate(user.metadata.lastSignInTime), accent),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _tr(
                          'Les informations sont fournies par Firebase Authentication. Votre adresse e-mail ne peut pas être modifiée depuis cet écran.',
                          'Account information comes from Firebase Authentication. Your email address cannot be changed on this screen.',
                          'تُعرض معلومات الحساب من Firebase Authentication. لا يمكن تغيير بريدك الإلكتروني من هذه الصفحة.',
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
