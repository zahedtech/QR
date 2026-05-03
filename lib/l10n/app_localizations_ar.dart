// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'مول QR';

  @override
  String get homeTitle => 'الرئيسية';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsAccountSummary => 'الحساب';

  @override
  String get settingsNoEmail => 'مسجّل الدخول';

  @override
  String get destinationUrlLabel => 'الوجهة (تفتح بعد المسح)';

  @override
  String get destinationUrlEmpty => 'أدخل رابط وجهة يبدأ بـ https://';

  @override
  String get homeSegmentSimpleLink => 'رابط بسيط';

  @override
  String get homeSegmentSmartStore => 'متاجر التطبيقات';

  @override
  String get smartStoreConfiguratorSubtitle => 'توجيه ذكي';

  @override
  String get generatedCampaignHeading => 'حملة مولَّدة';

  @override
  String get homeSimpleHeroLine1 => 'QR ثابت';

  @override
  String get homeSimpleHeroLine2 => 'لرابطك';

  @override
  String get homeSimpleHubSubtitle =>
      'الرمز يشير إلى رابط مسح ثابت؛ يمكنك تغيير الوجهة لاحقاً دون إعادة الطباعة.';

  @override
  String get homeTitleHint => 'عنوان اختياري…';

  @override
  String get scanPhone => 'هاتف';

  @override
  String get scanTablet => 'لوحي';

  @override
  String get scanDesktop => 'حاسوب';

  @override
  String get scanOther => 'أخرى';

  @override
  String get catalogDelete => 'حذف';

  @override
  String get catalogDeleteConfirmTitle => 'حذف هذا العنصر؟';

  @override
  String get catalogDeleteConfirmBody =>
      'سيُزال من قائمتك. قد تتوقف الروابط المتتبعة عن العمل.';

  @override
  String get catalogMigrateToHub => 'ترقية إلى رابط ثابت مع تتبع';

  @override
  String get catalogMigrateSuccess => 'تمت الترقية وتحديث معاينة الرمز.';

  @override
  String get legacyPlainQrBanner =>
      'هذا الرمز يشفر الرابط مباشرة. ترقّ للحصول على رمز ثابت وإحصائيات مسح.';

  @override
  String get stableScanUrlLabel => 'رابط المسح الثابت (داخل QR)';

  @override
  String get destinationCurrentLabel => 'الوجهة بعد المسح';

  @override
  String get statisticsSubtitleUserOnly =>
      'روابطك فقط — تُحسب المسحات عبر التوجيه.';

  @override
  String get statisticsEmpty => 'احفظ رابطاً من الرئيسية لتظهر الإحصائيات.';

  @override
  String get statisticsNoScansYet => 'لا مسجلات مسح لهذا الرابط بعد.';

  @override
  String get statisticsLegacyNote =>
      'رابط QR مباشر — تُسجَّل المسحات هنا فقط كما في النسخة القديمة.';

  @override
  String get catalogDeleteDone => 'تم الحذف';

  @override
  String get dashboardTitle => 'الإحصائيات';

  @override
  String get payloadLabel => 'المحتوى أو الرابط';

  @override
  String get titleLabel => 'العنوان (اختياري)';

  @override
  String get save => 'حفظ';

  @override
  String get openStore => 'متجر التطبيقات';

  @override
  String get platformLabel => 'المنصة';

  @override
  String get totalRecords => 'إجمالي السجلات';

  @override
  String get pendingLabel => 'في انتظار المزامنة';

  @override
  String get lastActivity => 'آخر نشاط';

  @override
  String get noneYet => 'لا يوجد بعد';

  @override
  String get emptyList => 'لا توجد رموز QR بعد. أضف واحداً أدناه.';

  @override
  String get payloadEmpty => 'أدخل محتوى للترميز.';

  @override
  String get payloadTooLong => 'يجب ألا يتجاوز المحتوى 2048 حرفاً.';

  @override
  String get syncPending => 'قيد الانتظار';

  @override
  String get syncSynced => 'متزامن';

  @override
  String get syncFailed => 'فشل';

  @override
  String errorWithMessage(String message) {
    return 'خطأ: $message';
  }

  @override
  String get smartQrTab => 'QR ذكي';

  @override
  String get storeLinksTitle => 'روابط المتاجر';

  @override
  String get appleStoreUrl => 'متجر آبل';

  @override
  String get googlePlayUrl => 'متجر جوجل بلاي';

  @override
  String get redirectBaseUrl => 'صفحة التوجيه الذكي (HTTPS)';

  @override
  String get generateSmartQr => 'توليد QR الذكي';

  @override
  String get flowOneQr => 'واحد QR';

  @override
  String get flowDeviceCheck => 'فحص نوع الجهاز';

  @override
  String get flowAppStore => 'App Store';

  @override
  String get flowGooglePlay => 'Google Play';

  @override
  String get qrSmartCaption => 'هذا الـ QR يشير إلى صفحة التوجيه الذكي';

  @override
  String get downloadQrImage => 'تحميل صورة QR';

  @override
  String get shareQr => 'مشاركة';

  @override
  String get shareQrSubject => 'رابط المتاجر الذكي';

  @override
  String get scanStatsTitle => 'إحصائيات المسح';

  @override
  String get scanTotal => 'إجمالي القراءات';

  @override
  String get scanIos => 'آيفون / آيباد';

  @override
  String get scanAndroid => 'أندرويد';

  @override
  String get urlInvalid => 'أدخل رابطاً صحيحاً يبدأ بـ https://';

  @override
  String get smartUrlTooLong => 'الرابط طويل جداً (الحد 2048). قصّر الروابط.';

  @override
  String get fillAllFields => 'أكمل روابط آبل وجوجل وصفحة التوجيه';

  @override
  String get savedToGallery => 'تم الحفظ في الألبوم';

  @override
  String get permissionDenied => 'الإذن مرفوض';

  @override
  String get authSignInSubtitle => 'سجّل الدخول بالبريد وكلمة المرور.';

  @override
  String get authRegisterSubtitle => 'أنشئ حساباً بالبريد وكلمة المرور.';

  @override
  String get authEmailLabel => 'البريد الإلكتروني';

  @override
  String get authPasswordLabel => 'كلمة المرور';

  @override
  String get authFieldRequired => 'هذا الحقل مطلوب.';

  @override
  String get authInvalidEmail => 'أدخل بريداً إلكترونياً صالحاً.';

  @override
  String get authUserDisabled => 'تم تعطيل هذا الحساب.';

  @override
  String get authWrongCredentials => 'البريد أو كلمة المرور غير صحيحة.';

  @override
  String get authEmailInUse => 'يوجد حساب مسبقاً لهذا البريد.';

  @override
  String get authWeakPassword => 'يجب أن تكون كلمة المرور 6 أحرف على الأقل.';

  @override
  String get authTooManyRequests => 'محاولات كثيرة. حاول لاحقاً.';

  @override
  String get authSignIn => 'تسجيل الدخول';

  @override
  String get authRegister => 'تسجيل';

  @override
  String get authHaveAccount => 'لديك حساب؟ تسجيل الدخول';

  @override
  String get authNeedAccount => 'تحتاج حساباً؟ إنشاء حساب';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get saveHomeQr => 'حفظ في الكتالوج';

  @override
  String get saveSmartCampaign => 'حفظ الحملة في الكتالوج';

  @override
  String get campaignSaved => 'تم حفظ الحملة في الكتالوج';

  @override
  String get campaignUpdated => 'تم تحديث الحملة';

  @override
  String get newCampaign => 'حملة جديدة';

  @override
  String get editRecord => 'تعديل';

  @override
  String get recordKindHome => 'QR رئيسية';

  @override
  String get recordKindSmart => 'متجر ذكي';

  @override
  String get scanGlobalTitle => 'الكل (عالمي)';

  @override
  String get scanCampaignTitle => 'هذه الحملة';

  @override
  String get saveBeforeShareHint => 'ولّد رمز QR أولاً.';

  @override
  String get noCampaignStats => 'لا توجد حملات ذكية في الكتالوج بعد.';

  @override
  String get untitledCampaign => 'حملة بلا عنوان';

  @override
  String get catalogHeroSubtitle =>
      'رابط واحد يوجّه المستخدمين إلى المتجر المناسب لجهازهم.';

  @override
  String get savedQrTab => 'روابطي';

  @override
  String get catalogPageTitle => 'رموز QR المحفوظة';

  @override
  String get catalogPageSubtitle =>
      'كل ما أنشأته من الرئيسية أو الـ QR الذكي يُحفظ في السحابة لحسابك. اضغط عنصراً لعرض الرابط والتعديل ومعاينة الرمز.';

  @override
  String get catalogDetailSection => 'الرابط والمعاينة';

  @override
  String savedQrScanCount(String count) {
    return '$count مسحة';
  }

  @override
  String get userTotalScansTitle => 'إجمالي المسح (روابطك المحفوظة)';
}
