import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:url_launcher/url_launcher.dart';

class DeviceService {
  /// Play Store search / listing — replace with your package when published.
  static final Uri playStoreUri = Uri.parse(
    'https://play.google.com/store/apps/details?id=com.hcod.mall',
  );

  /// App Store — replace with your app id when published.
  static final Uri appStoreUri = Uri.parse(
    'https://apps.apple.com/us/app/%D9%85%D9%88%D9%84/id6759605412',
  );

  static String get platformLabel {
    if (kIsWeb) return 'Web';
    if (Platform.isAndroid) return 'Android';
    if (Platform.isIOS) return 'iOS';
    return Platform.operatingSystem;
  }

  static Uri get storeListingUri {
    if (kIsWeb) return playStoreUri;
    if (Platform.isAndroid) return playStoreUri;
    if (Platform.isIOS) return appStoreUri;
    return playStoreUri;
  }

  static Future<void> openStoreListing() async {
    final u = storeListingUri;
    if (await canLaunchUrl(u)) {
      await launchUrl(u, mode: LaunchMode.externalApplication);
    }
  }
}
