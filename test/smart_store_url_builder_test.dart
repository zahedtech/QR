import 'package:flutter_test/flutter_test.dart';
import 'package:qr_mall/services/smart_store_url_builder.dart';

void main() {
  group('SmartStoreUrlBuilder', () {
    test('root base becomes store_redirect.html with store query params', () {
      final u = SmartStoreUrlBuilder.build(
        base: 'https://mall-qr.web.app/',
        iosUrl: 'https://apps.apple.com/example',
        androidUrl: 'https://play.google.com/store/apps/details?id=com.example',
      );
      expect(u, isNotNull);
      expect(u!, contains('store_redirect.html'));
      expect(u.contains('ios='), isTrue);
      expect(u.contains('android='), isTrue);
      expect(u.startsWith('https://mall-qr.web.app/store_redirect.html'), isTrue);
    });

    test('explicit store_redirect path is preserved', () {
      final u = SmartStoreUrlBuilder.build(
        base: 'https://mall-qr.web.app/store_redirect.html',
        iosUrl: 'https://a.com',
        androidUrl: 'https://b.com',
      );
      expect(u, isNotNull);
      expect(u!.split('?').first, 'https://mall-qr.web.app/store_redirect.html');
    });

    test('campaignId adds cid query and maps to Firestore doc id', () {
      const id = '550e8400-e29b-41d4-a716-446655440000';
      expect(
        SmartStoreUrlBuilder.campaignStatsDocId(id),
        'c_550e8400-e29b-41d4-a716-446655440000',
      );
      final u = SmartStoreUrlBuilder.build(
        base: 'https://mall-qr.web.app/store_redirect.html',
        iosUrl: 'https://a.com',
        androidUrl: 'https://b.com',
        campaignId: id,
      );
      expect(u, isNotNull);
      expect(u!, contains('cid=$id'));
    });
  });
}
