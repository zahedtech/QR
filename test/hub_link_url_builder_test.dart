import 'package:flutter_test/flutter_test.dart';
import 'package:qr_mall/services/hub_link_url_builder.dart';

const _uuidSample = '550e8400-e29b-41d4-a716-446655440000';

void main() {
  group('HubLinkUrlBuilder', () {
    test('buildStableScanUrl embeds rid query', () {
      const rid = '550e8400-e29b-41d4-a716-446655440000';
      final url = HubLinkUrlBuilder.buildStableScanUrl(recordId: rid)!;
      expect(url, contains('link_redirect.html'));
      expect(url, contains('rid=$rid'));
      expect(url.startsWith('https://'), isTrue);
    });

    test('buildStableScanUrl rejects bad id', () {
      expect(HubLinkUrlBuilder.buildStableScanUrl(recordId: 'not-uuid'), isNull);
    });

    test('isStableHubPayload detects hub URLs', () {
      expect(
        HubLinkUrlBuilder.isStableHubPayload(
          'https://qr-mall.web.app/link_redirect.html?rid=$_uuidSample',
        ),
        isTrue,
      );
      expect(
        HubLinkUrlBuilder.isStableHubPayload('https://example.com'),
        isFalse,
      );
    });
  });
}
