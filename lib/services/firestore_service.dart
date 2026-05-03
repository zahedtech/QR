import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';

import '../models/qr_record.dart';
import 'hub_link_url_builder.dart';
import 'smart_store_url_builder.dart';

class FirestoreService {
  FirestoreService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;
  static const String subcollectionName = 'qr_records';
  static const String redirectRegistryCollection = 'redirect_registry';
  final _uuid = const Uuid();

  CollectionReference<Map<String, dynamic>>? _recordsCol(String? uid) {
    if (uid == null) return null;
    return _db
        .collection('users')
        .doc(uid)
        .collection(subcollectionName);
  }

  Stream<List<QrRecord>> watchRecords() {
    return _auth.authStateChanges().asyncExpand((user) {
      final col = _recordsCol(user?.uid);
      if (col == null) {
        return Stream.value(<QrRecord>[]);
      }
      return col.orderBy('createdAt', descending: true).snapshots().map(
            (snap) => snap.docs.map(QrRecord.fromDoc).toList(),
          );
    });
  }

  Stream<DashboardStats> watchDashboardStats() {
    return _auth.authStateChanges().asyncExpand((user) {
      final col = _recordsCol(user?.uid);
      if (col == null) {
        return Stream.value(
          const DashboardStats(
            totalDocs: 0,
            pendingWrites: 0,
            lastCreatedAt: null,
          ),
        );
      }
      return col.orderBy('createdAt', descending: true).snapshots().map(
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
    });
  }

  DocumentReference<Map<String, dynamic>> _redirectRegistryDoc(String recordId) =>
      _db.collection(redirectRegistryCollection).doc(recordId);

  /// Hub link: [payload] on disk is always the stable [link_redirect.html] URL;
  /// visitors resolve [destinationUrl] via [redirect_registry].
  Future<void> createRecord({
    String? title,
    required String destinationUrl,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('Not signed in');
    }
    final destErr = HubLinkUrlBuilder.validateHttpsUrl(destinationUrl);
    if (destErr != null) {
      throw ArgumentError('destinationUrl');
    }
    final col = _recordsCol(uid)!;
    final id = _uuid.v4();
    final stable = HubLinkUrlBuilder.buildStableScanUrl(recordId: id);
    if (stable == null) {
      throw StateError('Could not build stable hub URL');
    }
    final dest = destinationUrl.trim();
    final batch = _db.batch();
    batch.set(col.doc(id), {
      'kind': 'home',
      'title': title,
      'payload': stable,
      'destinationUrl': dest,
      'scanCount': 0,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.set(_redirectRegistryDoc(id), {
      'ownerUid': uid,
      'destinationUrl': dest,
      'kind': 'hub',
    });
    await batch.commit();
  }

  Future<void> migrateLegacyHomeToHub({required String recordId}) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('Not signed in');
    final ref = _recordsCol(uid)!.doc(recordId);
    final snap = await ref.get();
    if (!snap.exists) throw StateError('Record missing');
    final data = snap.data() ?? {};
    if ((data['kind'] as String? ?? 'home') != 'home') {
      throw StateError('Not a home record');
    }
    final payload = (data['payload'] as String? ?? '').trim();
    if (HubLinkUrlBuilder.isStableHubPayload(payload)) return;
    final destErr = HubLinkUrlBuilder.validateHttpsUrl(payload);
    if (destErr != null) throw ArgumentError('payload');
    final stable = HubLinkUrlBuilder.buildStableScanUrl(recordId: recordId);
    if (stable == null) throw StateError('Stable URL');
    final batch = _db.batch();
    batch.update(ref, {
      'payload': stable,
      'destinationUrl': payload,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.set(_redirectRegistryDoc(recordId), {
      'ownerUid': uid,
      'destinationUrl': payload,
      'kind': 'hub',
    });
    await batch.commit();
  }

  Future<void> deleteRecord(String recordId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('Not signed in');
    final ref = _recordsCol(uid)!.doc(recordId);
    final snap = await ref.get();
    if (!snap.exists) return;
    final data = snap.data() ?? {};
    final payload = (data['payload'] as String? ?? '').trim();
    final hasRegistry = data['destinationUrl'] != null ||
        HubLinkUrlBuilder.isStableHubPayload(payload);
    final batch = _db.batch();
    batch.delete(ref);
    if (hasRegistry) {
      batch.delete(_redirectRegistryDoc(recordId));
    }
    await batch.commit();
  }

  /// Creates a smart-store campaign; [campaignId] must match the `cid` query in the published link.
  Future<void> createSmartRecord({
    required String campaignId,
    String? title,
    required String appleUrl,
    required String googleUrl,
    required String redirectBase,
    required String payload,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('Not signed in');
    }
    final col = _recordsCol(uid)!;
    await col.doc(campaignId).set({
      'kind': 'smartStore',
      'campaignId': campaignId,
      'title': title,
      'appleUrl': appleUrl.trim(),
      'googleUrl': googleUrl.trim(),
      'redirectBase': redirectBase.trim(),
      'payload': payload.trim(),
      'scanCount': 0,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Plain home QR (legacy): encoded content is exactly [payload].
  Future<void> updateLegacyHomeRecord({
    required String id,
    String? title,
    required String payload,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('Not signed in');
    await _recordsCol(uid)!.doc(id).update({
      'title': title,
      'payload': payload.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Hub home: stable QR unchanged; only title + destination update.
  Future<void> updateHubHomeRecord({
    required String id,
    String? title,
    required String destinationUrl,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('Not signed in');
    final destErr = HubLinkUrlBuilder.validateHttpsUrl(destinationUrl);
    if (destErr != null) throw ArgumentError('destinationUrl');
    final dest = destinationUrl.trim();
    final batch = _db.batch();
    batch.update(_recordsCol(uid)!.doc(id), {
      'title': title,
      'destinationUrl': dest,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.set(
      _redirectRegistryDoc(id),
      {'destinationUrl': dest},
      SetOptions(merge: true),
    );
    await batch.commit();
  }

  Future<void> updateSmartRecord({
    required String id,
    required String campaignId,
    String? title,
    required String appleUrl,
    required String googleUrl,
    required String redirectBase,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('Not signed in');
    final url = SmartStoreUrlBuilder.build(
      base: redirectBase,
      iosUrl: appleUrl,
      androidUrl: googleUrl,
      campaignId: campaignId,
      ownerUid: uid,
    );
    if (url == null) {
      throw ArgumentError('Could not build smart store URL');
    }
    await _recordsCol(uid)!.doc(id).update({
      'title': title,
      'appleUrl': appleUrl.trim(),
      'googleUrl': googleUrl.trim(),
      'redirectBase': redirectBase.trim(),
      'payload': url,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// `users/{uid}/counters/summary` — total scans across smart links (incremented from redirect).
  Stream<int> watchUserTotalScans() {
    return _auth.authStateChanges().asyncExpand((user) {
      final uid = user?.uid;
      if (uid == null) {
        return Stream.value(0);
      }
      return _db
          .collection('users')
          .doc(uid)
          .collection('counters')
          .doc('summary')
          .snapshots()
          .map((s) {
            final v = s.data()?['totalScans'];
            return v is num ? v.toInt() : 0;
          });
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
