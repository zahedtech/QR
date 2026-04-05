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
  String get dashboardTitle => 'لوحة الإحصائيات';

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
}
