import 'package:flutter_test/flutter_test.dart';
import 'package:qr_mall/models/qr_record.dart';

void main() {
  test('payload validation', () {
    expect(QrRecord.validatePayload('   '), 'empty');
    expect(QrRecord.validatePayload('ok'), isNull);
    final long = List.filled(QrRecord.maxPayloadLength + 1, 'a').join();
    expect(QrRecord.validatePayload(long), 'tooLong');
  });
}
