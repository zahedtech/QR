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
}
