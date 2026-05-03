import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/hub_link_url_builder.dart';

enum SyncStatus { pending, synced, failed }

enum QrRecordKind { home, smartStore }

class QrRecord {
  const QrRecord({
    required this.id,
    this.title,
    required this.payload,
    this.destinationUrl,
    this.createdAt,
    required this.syncStatus,
    this.kind = QrRecordKind.home,
    this.campaignId,
    this.appleUrl,
    this.googleUrl,
    this.redirectBase,
    this.scanCount = 0,
  });

  final String id;
  final String? title;
  /// Encoded QR content (stable hub URL or smart-store URL).
  final String payload;
  /// Where visitors land after scanning (hub links only); synced to [redirect_registry].
  final String? destinationUrl;
  final DateTime? createdAt;
  final SyncStatus syncStatus;
  final QrRecordKind kind;
  /// Same as document id for smart campaigns; used for `scan_stats` and `cid` in the link.
  final String? campaignId;
  final String? appleUrl;
  final String? googleUrl;
  final String? redirectBase;
  final int scanCount;

  /// Hub-style home record: stable QR via redirect + editable destination.
  bool get isHubHome =>
      kind == QrRecordKind.home &&
      (destinationUrl != null ||
          HubLinkUrlBuilder.isStableHubPayload(payload));

  /// Legacy plain-text / direct URL encoded in QR (no redirect tracking).
  bool get isLegacyPlainHome =>
      kind == QrRecordKind.home &&
      destinationUrl == null &&
      !HubLinkUrlBuilder.isStableHubPayload(payload);

  static const int maxPayloadLength = 2048;

  static String? validatePayload(String raw) {
    final t = raw.trim();
    if (t.isEmpty) return 'empty';
    if (t.length > maxPayloadLength) return 'tooLong';
    return null;
  }

  factory QrRecord.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final created = (data['createdAt'] as Timestamp?)?.toDate();
    final pending = doc.metadata.hasPendingWrites;
    final kindStr = data['kind'] as String? ?? 'home';
    final kind = kindStr == 'smartStore'
        ? QrRecordKind.smartStore
        : QrRecordKind.home;
    final sc = data['scanCount'];
    final scanCount = sc is num ? sc.toInt() : 0;
    return QrRecord(
      id: doc.id,
      title: data['title'] as String?,
      payload: data['payload'] as String? ?? '',
      destinationUrl: data['destinationUrl'] as String?,
      createdAt: created,
      syncStatus: pending ? SyncStatus.pending : SyncStatus.synced,
      kind: kind,
      campaignId: data['campaignId'] as String?,
      appleUrl: data['appleUrl'] as String?,
      googleUrl: data['googleUrl'] as String?,
      redirectBase: data['redirectBase'] as String?,
      scanCount: scanCount,
    );
  }
}
