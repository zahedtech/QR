import 'package:cloud_firestore/cloud_firestore.dart';

enum SyncStatus { pending, synced, failed }

class QrRecord {
  const QrRecord({
    required this.id,
    this.title,
    required this.payload,
    this.createdAt,
    required this.syncStatus,
  });

  final String id;
  final String? title;
  final String payload;
  final DateTime? createdAt;
  final SyncStatus syncStatus;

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
    return QrRecord(
      id: doc.id,
      title: data['title'] as String?,
      payload: data['payload'] as String? ?? '',
      createdAt: created,
      syncStatus: pending ? SyncStatus.pending : SyncStatus.synced,
    );
  }
}
