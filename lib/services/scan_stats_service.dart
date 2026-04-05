import 'package:cloud_firestore/cloud_firestore.dart';

/// Firestore-backed counters updated by hosted [store_redirect.html] (demo rules).
class ScanStats {
  const ScanStats({
    required this.total,
    required this.ios,
    required this.android,
  });

  final int total;
  final int ios;
  final int android;
}

class ScanStatsService {
  ScanStatsService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  static const String docPath = 'scan_stats/global';

  Stream<ScanStats> watchGlobal() {
    return _db.doc(docPath).snapshots().map((snap) {
      final m = snap.data();
      int n(dynamic v) => (v is num) ? v.toInt() : 0;
      return ScanStats(
        total: n(m?['total']),
        ios: n(m?['ios']),
        android: n(m?['android']),
      );
    });
  }
}
