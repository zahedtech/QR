/// Builds the single HTTPS string encoded in the smart QR (query: ios, android).
class SmartStoreUrlBuilder {
  SmartStoreUrlBuilder._();

  static const int maxEncodedLength = 2048;

  /// Returns null if invalid; error codes: empty, invalid
  static String? validateHttpsUrl(String raw) {
    final t = raw.trim();
    if (t.isEmpty) return 'empty';
    final u = Uri.tryParse(t);
    if (u == null || u.scheme != 'https' || !u.hasAuthority) return 'invalid';
    return null;
  }

  /// Composes [base] with `ios` and `android` query params. Returns null if too long or bad base.
  static String? build({
    required String base,
    required String iosUrl,
    required String androidUrl,
  }) {
    final b = Uri.tryParse(base.trim());
    if (b == null || b.scheme != 'https' || !b.hasAuthority) return null;
    final out = b.replace(
      queryParameters: <String, String>{
        'ios': iosUrl.trim(),
        'android': androidUrl.trim(),
      },
    );
    final s = out.toString();
    if (s.length > maxEncodedLength) return null;
    return s;
  }
}
