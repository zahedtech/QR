// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'QR Mall';

  @override
  String get homeTitle => 'Home';

  @override
  String get dashboardTitle => 'Dashboard';

  @override
  String get payloadLabel => 'Content or URL';

  @override
  String get titleLabel => 'Title (optional)';

  @override
  String get save => 'Save';

  @override
  String get openStore => 'App store';

  @override
  String get platformLabel => 'Platform';

  @override
  String get totalRecords => 'Total records';

  @override
  String get pendingLabel => 'Pending sync';

  @override
  String get lastActivity => 'Last activity';

  @override
  String get noneYet => 'None yet';

  @override
  String get emptyList => 'No QR codes yet. Add one below.';

  @override
  String get payloadEmpty => 'Enter content to encode.';

  @override
  String get payloadTooLong => 'Content must be at most 2048 characters.';

  @override
  String get syncPending => 'Pending';

  @override
  String get syncSynced => 'Synced';

  @override
  String get syncFailed => 'Failed';

  @override
  String errorWithMessage(String message) {
    return 'Error: $message';
  }

  @override
  String get smartQrTab => 'Smart QR';

  @override
  String get storeLinksTitle => 'Store links';

  @override
  String get appleStoreUrl => 'Apple App Store';

  @override
  String get googlePlayUrl => 'Google Play';

  @override
  String get redirectBaseUrl => 'Smart redirect page (HTTPS)';

  @override
  String get generateSmartQr => 'Generate smart QR';

  @override
  String get flowOneQr => 'One QR';

  @override
  String get flowDeviceCheck => 'Device check';

  @override
  String get flowAppStore => 'App Store';

  @override
  String get flowGooglePlay => 'Google Play';

  @override
  String get qrSmartCaption => 'This QR opens the smart redirect page';

  @override
  String get downloadQrImage => 'Download QR image';

  @override
  String get shareQr => 'Share';

  @override
  String get shareQrSubject => 'Smart store link';

  @override
  String get scanStatsTitle => 'Scan statistics';

  @override
  String get scanTotal => 'Total scans';

  @override
  String get scanIos => 'iPhone / iPad';

  @override
  String get scanAndroid => 'Android';

  @override
  String get urlInvalid => 'Enter a valid https:// link';

  @override
  String get smartUrlTooLong =>
      'Smart link is too long (max 2048). Shorten URLs.';

  @override
  String get fillAllFields => 'Fill Apple, Google, and redirect base URLs';

  @override
  String get savedToGallery => 'Saved to gallery';

  @override
  String get permissionDenied => 'Permission denied';
}
