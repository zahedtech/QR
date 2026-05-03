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
  String get settingsTitle => 'Settings';

  @override
  String get settingsAccountSummary => 'Account';

  @override
  String get settingsNoEmail => 'Signed in';

  @override
  String get destinationUrlLabel => 'Destination (opens after scan)';

  @override
  String get destinationUrlEmpty => 'Enter a destination https link.';

  @override
  String get homeSegmentSimpleLink => 'Simple link';

  @override
  String get homeSegmentSmartStore => 'App stores';

  @override
  String get smartStoreConfiguratorSubtitle => 'Smart redirect';

  @override
  String get generatedCampaignHeading => 'Generated campaign';

  @override
  String get homeSimpleHeroLine1 => 'Stable QR for';

  @override
  String get homeSimpleHeroLine2 => 'your link';

  @override
  String get homeSimpleHubSubtitle =>
      'The QR encodes a fixed scan URL; you can change the destination later without reprinting.';

  @override
  String get homeTitleHint => 'Optional label…';

  @override
  String get scanPhone => 'Phone';

  @override
  String get scanTablet => 'Tablet';

  @override
  String get scanDesktop => 'Desktop';

  @override
  String get scanOther => 'Other';

  @override
  String get catalogDelete => 'Delete';

  @override
  String get catalogDeleteConfirmTitle => 'Delete this item?';

  @override
  String get catalogDeleteConfirmBody =>
      'It will be removed from your list. Printed QR codes will stop working for tracked links.';

  @override
  String get catalogMigrateToHub => 'Upgrade to stable tracked link';

  @override
  String get catalogMigrateSuccess => 'Link upgraded. QR preview updated.';

  @override
  String get legacyPlainQrBanner =>
      'This QR encodes your URL directly. Upgrade for a stable code and scan stats.';

  @override
  String get stableScanUrlLabel => 'Stable scan URL (in QR)';

  @override
  String get destinationCurrentLabel => 'Destination after scan';

  @override
  String get statisticsSubtitleUserOnly =>
      'Your links only — scans counted via redirect.';

  @override
  String get statisticsEmpty => 'Save a link from Home to see statistics here.';

  @override
  String get statisticsNoScansYet => 'No scans recorded yet for this link.';

  @override
  String get statisticsLegacyNote =>
      'Direct QR link — only saves made before upgrade log scans here.';

  @override
  String get catalogDeleteDone => 'Item removed';

  @override
  String get dashboardTitle => 'Statistics';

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

  @override
  String get authSignInSubtitle => 'Sign in with your email and password.';

  @override
  String get authRegisterSubtitle =>
      'Create an account with email and password.';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authFieldRequired => 'This field is required.';

  @override
  String get authInvalidEmail => 'Enter a valid email address.';

  @override
  String get authUserDisabled => 'This account has been disabled.';

  @override
  String get authWrongCredentials => 'Incorrect email or password.';

  @override
  String get authEmailInUse => 'An account already exists for this email.';

  @override
  String get authWeakPassword => 'Password must be at least 6 characters.';

  @override
  String get authTooManyRequests => 'Too many attempts. Try again later.';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authRegister => 'Register';

  @override
  String get authHaveAccount => 'Already have an account? Sign in';

  @override
  String get authNeedAccount => 'Need an account? Register';

  @override
  String get signOut => 'Sign out';

  @override
  String get saveHomeQr => 'Save to catalog';

  @override
  String get saveSmartCampaign => 'Save campaign to catalog';

  @override
  String get campaignSaved => 'Campaign saved to catalog';

  @override
  String get campaignUpdated => 'Campaign updated';

  @override
  String get newCampaign => 'New campaign';

  @override
  String get editRecord => 'Edit';

  @override
  String get recordKindHome => 'Home QR';

  @override
  String get recordKindSmart => 'Smart store';

  @override
  String get scanGlobalTitle => 'All campaigns (global)';

  @override
  String get scanCampaignTitle => 'This campaign';

  @override
  String get saveBeforeShareHint => 'Generate a QR first.';

  @override
  String get noCampaignStats => 'No smart campaigns in catalog yet.';

  @override
  String get untitledCampaign => 'Untitled campaign';

  @override
  String get catalogHeroSubtitle =>
      'A single link that sends users to the right store for their device.';

  @override
  String get savedQrTab => 'My links';

  @override
  String get catalogPageTitle => 'Saved QR codes';

  @override
  String get catalogPageSubtitle =>
      'Everything you created from Home or Smart QR is stored in the cloud for your account. Tap an item to see the link, edit fields, and preview the QR.';

  @override
  String get catalogDetailSection => 'Link and preview';

  @override
  String savedQrScanCount(String count) {
    return '$count scans';
  }

  @override
  String get userTotalScansTitle => 'Your total scans (saved links)';
}
