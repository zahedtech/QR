import 'smart_store_url_builder.dart';

/// Builds the stable HTTPS URL encoded in hub QR codes ([link_redirect.html]?rid=…).
class HubLinkUrlBuilder {
  HubLinkUrlBuilder._();

  static const String redirectAssetPath = '/link_redirect.html';

  /// Default hosting origin (matches [DefaultFirebaseOptions] web domain).
  static const String defaultHostedOrigin = 'https://qr-mall.web.app';

  static String? validateHttpsUrl(String raw) =>
      SmartStoreUrlBuilder.validateHttpsUrl(raw);

  /// Whether [payload] is our hub redirect URL (stable scan link).
  static bool isStableHubPayload(String payload) {
    final p = payload.trim();
    return p.contains(redirectAssetPath) &&
        (p.contains('rid=') || p.contains('&rid='));
  }

  /// Returns stable scan URL or null if invalid base / too long.
  static String? buildStableScanUrl({
    required String recordId,
    String hostedOrigin = defaultHostedOrigin,
  }) {
    final rid = recordId.trim();
    if (!_isUuid(rid)) return null;
    final origin = hostedOrigin.trim().replaceAll(RegExp(r'/$'), '');
    final base = Uri.parse(origin).replace(
      path: redirectAssetPath,
      queryParameters: {'rid': rid},
    );
    final s = base.toString();
    if (s.length > SmartStoreUrlBuilder.maxEncodedLength) return null;
    return s;
  }

  static bool _isUuid(String s) {
    return RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    ).hasMatch(s);
  }
}
