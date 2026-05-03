/// Builds the single HTTPS string encoded in the smart QR (query: ios, android).
///
/// The [base] URL is normalized so the path is always `/store_redirect.html` when
/// the user enters only the site root (e.g. `https://mall-qr.web.app/`). Otherwise
/// opening `/?ios=…&android=…` would load the Flutter SPA instead of the redirect script.
class SmartStoreUrlBuilder {
  SmartStoreUrlBuilder._();

  static const int maxEncodedLength = 2048;
  static const String redirectAssetPath = '/store_redirect.html';

  /// Returns null if invalid; error codes: empty, invalid
  static String? validateHttpsUrl(String raw) {
    final t = raw.trim();
    if (t.isEmpty) return 'empty';
    final u = Uri.tryParse(t);
    if (u == null || u.scheme != 'https' || !u.hasAuthority) return 'invalid';
    return null;
  }

  /// Firestore document id under `scan_stats/` for per-campaign counters ([store_redirect.html]).
  static String campaignStatsDocId(String campaignUuid) =>
      'c_${campaignUuid.trim()}';

  /// Composes [base] with `ios`, `android`, optional `cid`, and optional `uid` (owner)
  /// so [store_redirect.html] can increment per-user [scanCount].
  /// Returns null if too long or bad base.
  static String? build({
    required String base,
    required String iosUrl,
    required String androidUrl,
    String? campaignId,
    String? ownerUid,
  }) {
    final parsed = Uri.tryParse(base.trim());
    if (parsed == null || parsed.scheme != 'https' || !parsed.hasAuthority) {
      return null;
    }
    final b = _normalizeRedirectBase(parsed);
    final queryParameters = <String, String>{
      'ios': iosUrl.trim(),
      'android': androidUrl.trim(),
    };
    final cid = campaignId?.trim();
    if (cid != null && cid.isNotEmpty) {
      queryParameters['cid'] = cid;
    }
    final ou = ownerUid?.trim();
    if (ou != null && ou.isNotEmpty) {
      queryParameters['uid'] = ou;
    }
    final out = b.replace(queryParameters: queryParameters);
    final s = out.toString();
    if (s.length > maxEncodedLength) return null;
    return s;
  }

  /// Ensures the hosted [store_redirect.html] asset is used, not `/` (Flutter web shell).
  static Uri _normalizeRedirectBase(Uri u) {
    final p = u.path;
    final ok = p == redirectAssetPath ||
        p.endsWith(redirectAssetPath) ||
        p.endsWith('store_redirect.html');
    if (ok) return u;
    return u.replace(path: redirectAssetPath);
  }
}
