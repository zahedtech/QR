import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'QR Mall'**
  String get appTitle;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// No description provided for @dashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboardTitle;

  /// No description provided for @payloadLabel.
  ///
  /// In en, this message translates to:
  /// **'Content or URL'**
  String get payloadLabel;

  /// No description provided for @titleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title (optional)'**
  String get titleLabel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @openStore.
  ///
  /// In en, this message translates to:
  /// **'App store'**
  String get openStore;

  /// No description provided for @platformLabel.
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get platformLabel;

  /// No description provided for @totalRecords.
  ///
  /// In en, this message translates to:
  /// **'Total records'**
  String get totalRecords;

  /// No description provided for @pendingLabel.
  ///
  /// In en, this message translates to:
  /// **'Pending sync'**
  String get pendingLabel;

  /// No description provided for @lastActivity.
  ///
  /// In en, this message translates to:
  /// **'Last activity'**
  String get lastActivity;

  /// No description provided for @noneYet.
  ///
  /// In en, this message translates to:
  /// **'None yet'**
  String get noneYet;

  /// No description provided for @emptyList.
  ///
  /// In en, this message translates to:
  /// **'No QR codes yet. Add one below.'**
  String get emptyList;

  /// No description provided for @payloadEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter content to encode.'**
  String get payloadEmpty;

  /// No description provided for @payloadTooLong.
  ///
  /// In en, this message translates to:
  /// **'Content must be at most 2048 characters.'**
  String get payloadTooLong;

  /// No description provided for @syncPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get syncPending;

  /// No description provided for @syncSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get syncSynced;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get syncFailed;

  /// No description provided for @errorWithMessage.
  ///
  /// In en, this message translates to:
  /// **'Error: {message}'**
  String errorWithMessage(String message);

  /// No description provided for @smartQrTab.
  ///
  /// In en, this message translates to:
  /// **'Smart QR'**
  String get smartQrTab;

  /// No description provided for @storeLinksTitle.
  ///
  /// In en, this message translates to:
  /// **'Store links'**
  String get storeLinksTitle;

  /// No description provided for @appleStoreUrl.
  ///
  /// In en, this message translates to:
  /// **'Apple App Store'**
  String get appleStoreUrl;

  /// No description provided for @googlePlayUrl.
  ///
  /// In en, this message translates to:
  /// **'Google Play'**
  String get googlePlayUrl;

  /// No description provided for @redirectBaseUrl.
  ///
  /// In en, this message translates to:
  /// **'Smart redirect page (HTTPS)'**
  String get redirectBaseUrl;

  /// No description provided for @generateSmartQr.
  ///
  /// In en, this message translates to:
  /// **'Generate smart QR'**
  String get generateSmartQr;

  /// No description provided for @flowOneQr.
  ///
  /// In en, this message translates to:
  /// **'One QR'**
  String get flowOneQr;

  /// No description provided for @flowDeviceCheck.
  ///
  /// In en, this message translates to:
  /// **'Device check'**
  String get flowDeviceCheck;

  /// No description provided for @flowAppStore.
  ///
  /// In en, this message translates to:
  /// **'App Store'**
  String get flowAppStore;

  /// No description provided for @flowGooglePlay.
  ///
  /// In en, this message translates to:
  /// **'Google Play'**
  String get flowGooglePlay;

  /// No description provided for @qrSmartCaption.
  ///
  /// In en, this message translates to:
  /// **'This QR opens the smart redirect page'**
  String get qrSmartCaption;

  /// No description provided for @downloadQrImage.
  ///
  /// In en, this message translates to:
  /// **'Download QR image'**
  String get downloadQrImage;

  /// No description provided for @shareQr.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareQr;

  /// No description provided for @shareQrSubject.
  ///
  /// In en, this message translates to:
  /// **'Smart store link'**
  String get shareQrSubject;

  /// No description provided for @scanStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan statistics'**
  String get scanStatsTitle;

  /// No description provided for @scanTotal.
  ///
  /// In en, this message translates to:
  /// **'Total scans'**
  String get scanTotal;

  /// No description provided for @scanIos.
  ///
  /// In en, this message translates to:
  /// **'iPhone / iPad'**
  String get scanIos;

  /// No description provided for @scanAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android'**
  String get scanAndroid;

  /// No description provided for @urlInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid https:// link'**
  String get urlInvalid;

  /// No description provided for @smartUrlTooLong.
  ///
  /// In en, this message translates to:
  /// **'Smart link is too long (max 2048). Shorten URLs.'**
  String get smartUrlTooLong;

  /// No description provided for @fillAllFields.
  ///
  /// In en, this message translates to:
  /// **'Fill Apple, Google, and redirect base URLs'**
  String get fillAllFields;

  /// No description provided for @savedToGallery.
  ///
  /// In en, this message translates to:
  /// **'Saved to gallery'**
  String get savedToGallery;

  /// No description provided for @permissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Permission denied'**
  String get permissionDenied;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
