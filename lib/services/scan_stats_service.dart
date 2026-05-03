import 'package:cloud_firestore/cloud_firestore.dart';

import 'smart_store_url_builder.dart';

/// Firestore-backed counters updated by hosted redirect pages.
class ScanStats {
  const ScanStats({
    required this.total,
    this.ios = 0,
    this.android = 0,
    this.phone = 0,
    this.tablet = 0,
    this.desktop = 0,
    this.other = 0,
  });

  final int total;
  final int ios;
  final int android;
  final int phone;
  final int tablet;
  final int desktop;
  final int other;

  bool get hasModernDeviceBuckets =>
      phone > 0 || tablet > 0 || desktop > 0 || other > 0;
}

class ScanStatsService {
  ScanStatsService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  static const String docPath = 'scan_stats/global';

  Stream<ScanStats> watchGlobal() {
    return _db.doc(docPath).snapshots().map(_mapSnap);
  }

  /// Per-campaign document id: [SmartStoreUrlBuilder.campaignStatsDocId].
  Stream<ScanStats> watchCampaign(String campaignUuid) {
    final path =
        'scan_stats/${SmartStoreUrlBuilder.campaignStatsDocId(campaignUuid)}';
    return _db.doc(path).snapshots().map(_mapSnap);
  }

  /// Hub link stats (`scan_stats/h_<recordUuid>`).
  static String hubStatsDocId(String recordUuid) => 'h_$recordUuid';

  Stream<ScanStats> watchHubLink(String recordUuid) {
    final path = 'scan_stats/${hubStatsDocId(recordUuid)}';
    return _db.doc(path).snapshots().map(_mapSnap);
  }

  ScanStats _mapSnap(DocumentSnapshot<Map<String, dynamic>> snap) {
    final m = snap.data();
    int n(dynamic v) => (v is num) ? v.toInt() : 0;
    return ScanStats(
      total: n(m?['total']),
      ios: n(m?['ios']),
      android: n(m?['android']),
      phone: n(m?['phone']),
      tablet: n(m?['tablet']),
      desktop: n(m?['desktop']),
      other: n(m?['other']),
    );
  }
}
