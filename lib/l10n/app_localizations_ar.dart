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
}
