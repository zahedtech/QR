import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../models/qr_record.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;
  static const String collectionName = 'qr_records';
  final _uuid = const Uuid();

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(collectionName);

  Stream<List<QrRecord>> watchRecords() {
    return _col.orderBy('createdAt', descending: true).snapshots().map(
          (snap) => snap.docs.map(QrRecord.fromDoc).toList(),
        );
  }

  Stream<DashboardStats> watchDashboardStats() {
    return _col.orderBy('createdAt', descending: true).snapshots().map(
      (snap) {
        final docs = snap.docs;
        final pending = docs.where((d) => d.metadata.hasPendingWrites).length;
        DateTime? last;
        for (final d in docs) {
          final ts = d.data()['createdAt'] as Timestamp?;
          if (ts == null) continue;
          final dt = ts.toDate();
          if (last == null || dt.isAfter(last)) {
            last = dt;
          }
        }
        return DashboardStats(
          totalDocs: docs.length,
          pendingWrites: pending,
          lastCreatedAt: last,
        );
      },
    );
  }

  Future<void> createRecord({String? title, required String payload}) async {
    final id = _uuid.v4();
    await _col.doc(id).set({
      'title': title,
      'payload': payload.trim(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}

class DashboardStats {
  const DashboardStats({
    required this.totalDocs,
    required this.pendingWrites,
    this.lastCreatedAt,
  });

  final int totalDocs;
  final int pendingWrites;
  final DateTime? lastCreatedAt;
}
