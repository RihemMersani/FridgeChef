// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'FridgeChef';

  @override
  String get appTagline => 'اطبخ بما لديك!';

  @override
  String get welcomeBack => 'مرحبًا بعودتك!';

  @override
  String get loginSubtitle => 'سجّل الدخول لاكتشاف وصفاتك.';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get continueWithGoogle => 'المتابعة باستخدام Google';

  @override
  String get or => 'أو';

  @override
  String get noAccount => 'ليس لديك حساب بعد؟';

  @override
  String get register => 'إنشاء حساب';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String welcomeChef(String name) {
    return 'مرحبًا $name!';
  }

  @override
  String get homeSubtitle => 'مرحبًا بك في مطبخك الذكي.';

  @override
  String get myFridge => 'ثلاجتي';

  @override
  String get fridgeDescription => 'أدر مكوناتك واكتشف ما يمكنك طهيه.';

  @override
  String get openFridge => 'افتح ثلاجتي';

  @override
  String get ingredients => 'المكونات';

  @override
  String get viewIngredients => 'عرض المكونات';

  @override
  String get searchIngredient => 'ابحث عن مكون...';

  @override
  String get addIngredient => 'إضافة مكون';

  @override
  String get quantity => 'الكمية';

  @override
  String get unit => 'الوحدة';

  @override
  String get edit => 'تعديل';

  @override
  String get delete => 'حذف';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get aiChef => 'طاهيك الذكي';

  @override
  String get aiDescription => 'يحلل Gemini محتويات ثلاجتك ويقترح وصفات مخصصة.';

  @override
  String get generateRecipes => 'إنشاء وصفات بالذكاء الاصطناعي';

  @override
  String get generating => 'جارٍ إنشاء الوصفات...';

  @override
  String get aiRecipes => 'وصفاتي الذكية';

  @override
  String get viewRecipe => 'عرض الوصفة';

  @override
  String get requiredIngredients => 'المكونات المطلوبة';

  @override
  String get preparation => 'طريقة التحضير';

  @override
  String get finish => 'إنهاء';

  @override
  String get settings => 'الإعدادات';

  @override
  String get language => 'اللغة';

  @override
  String get lightMode => 'الوضع الفاتح';

  @override
  String get darkMode => 'الوضع الداكن';

  @override
  String get noIngredients => 'لم يتم العثور على مكونات.';

  @override
  String get emptyFridge => 'ثلاجتك فارغة!';

  @override
  String get noRecipes => 'لم يتم إنشاء وصفات.';

  @override
  String get loading => 'جارٍ التحميل...';

  @override
  String get error => 'حدث خطأ.';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get alreadyAccount => 'هل لديك حساب بالفعل؟';

  @override
  String get registerSubtitle => 'أنشئ حسابك للبدء.';

  @override
  String get createAccount => 'إنشاء الحساب';

  @override
  String get requiredField => 'هذا الحقل مطلوب.';

  @override
  String get invalidEmail => 'يرجى إدخال بريد إلكتروني صالح.';

  @override
  String get passwordRequired => 'يرجى إدخال كلمة المرور.';

  @override
  String get passwordTooShort => 'يجب أن تتكون كلمة المرور من 6 أحرف على الأقل.';

  @override
  String get passwordMismatch => 'كلمتا المرور غير متطابقتين.';

  @override
  String get loginSuccess => 'تم تسجيل الدخول بنجاح!';

  @override
  String get registerSuccess => 'تم إنشاء الحساب بنجاح!';

  @override
  String get authBadCredentials => 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get authEmailUsed => 'هذا البريد الإلكتروني مستخدم بالفعل.';

  @override
  String get authWeakPassword => 'كلمة المرور ضعيفة جدًا.';

  @override
  String get authDisabled => 'هذا الحساب معطّل.';

  @override
  String get authTooMany => 'محاولات كثيرة جدًا. حاول لاحقًا.';

  @override
  String get authNetwork => 'تحقق من اتصالك بالإنترنت.';

  @override
  String get authPopupBlocked => 'اسمح بالنوافذ المنبثقة في Chrome.';

  @override
  String get authMethodDisabled => 'طريقة تسجيل الدخول هذه معطّلة.';

  @override
  String get authDifferentProvider => 'يستخدم هذا الحساب طريقة تسجيل دخول أخرى.';

  @override
  String get authUnauthorizedDomain => 'هذا النطاق غير مسموح به من Firebase.';

  @override
  String get firebaseError => 'خطأ في Firebase';

  @override
  String get genericFailure => 'حدث خطأ غير متوقع.';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String fridgeCount(int count) {
    return '$count مكوّن في ثلاجتي';
  }

  @override
  String get chooseIngredient => 'اختر مكونًا';

  @override
  String get allIngredientsAdded => 'جميع المكونات موجودة بالفعل في ثلاجتك.';

  @override
  String addNamedIngredient(String name) {
    return 'إضافة $name';
  }

  @override
  String editNamedIngredient(String name) {
    return 'تعديل $name';
  }

  @override
  String ingredientAdded(String name) {
    return 'تمت إضافة $name إلى الثلاجة!';
  }

  @override
  String ingredientUpdated(String name) {
    return 'تم تعديل $name!';
  }

  @override
  String ingredientDeleted(String name) {
    return 'تم حذف $name من الثلاجة.';
  }

  @override
  String get deleteIngredientTitle => 'هل تريد حذف هذا المكون؟';

  @override
  String deleteIngredientQuestion(String name) {
    return 'هل تريد إزالة $name من الثلاجة؟';
  }

  @override
  String get quantityPositive => 'يرجى إدخال كمية موجبة.';

  @override
  String get quantityMissing => 'يرجى إدخال الكمية.';

  @override
  String get piece => 'قطعة';

  @override
  String get gram => 'غرام (g)';

  @override
  String get milliliter => 'ملليلتر (ml)';

  @override
  String piecesUnit(String count) {
    return '$count قطعة';
  }

  @override
  String singlePieceUnit(String count) {
    return '$count قطعة';
  }

  @override
  String get fridgeLoadError => 'تعذّر تحميل بيانات Firebase.';

  @override
  String get fridgeEmptyHint => 'أضف أول مكون لديك.';

  @override
  String get operationFailure => 'تعذّر تنفيذ العملية. حاول مجددًا.';

  @override
  String ingredientCount(int shown, int total) {
    return 'عرض $shown مكوّن من أصل $total';
  }

  @override
  String get noSearchResults => 'لم يتم العثور على مكونات.';

  @override
  String get tryOtherSearch => 'جرّب اسمًا أو فئة أخرى.';

  @override
  String get catalogEmpty => 'الكتالوج فارغ.';

  @override
  String get clearSearch => 'مسح البحث';

  @override
  String get ingredientCatalog => 'مكوناتي';

  @override
  String get availableAi => 'متوفر حسب الذكاء الاصطناعي';

  @override
  String get missingIngredient => 'مكون غير متوفر';

  @override
  String get aiAvailabilityNotice => 'التوفر حسب الذكاء الاصطناعي (تحقق من ثلاجتك).';

  @override
  String recipeCount(int count) {
    return 'تم إنشاء $count وصفة حسب محتويات ثلاجتك';
  }

  @override
  String recipeIngredientCount(int count) {
    return '$count مكونات';
  }

  @override
  String get aiResultTitle => 'لقد أعدّ طاهيك الذكي وصفات لك!';

  @override
  String get noRecipesHint => 'أضف المكونات ثم حاول مجددًا.';
}
