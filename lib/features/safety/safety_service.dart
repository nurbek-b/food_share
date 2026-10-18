import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/firestore_paths.dart';
import '../../core/services/firestore_service.dart';

enum ReportReason { spam, unsafeFood, rudeBehavior, fakeListing, other }

class BlockedUser {
  final String id;
  final String name;
  final DateTime? since;
  const BlockedUser({required this.id, required this.name, this.since});
}

/// Blocking and reporting. Blocks live in `users/{me}/blocks/{otherId}`
/// (owner-only); reports are write-only `reports/{id}` documents that only
/// moderators read.
class SafetyService {
  final FirestoreService _fs;
  SafetyService(this._fs);

  CollectionReference<Map<String, dynamic>> _blocks(String uid) => _fs
      .collection(FirestorePaths.users)
      .doc(uid)
      .collection(FirestorePaths.blocks);

  Stream<List<BlockedUser>> watchBlocked(String uid) {
    return _blocks(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs.map((d) {
            final data = d.data();
            final ts = data['createdAt'];
            return BlockedUser(
              id: d.id,
              name: data['name'] as String? ?? '',
              since: ts is Timestamp ? ts.toDate() : null,
            );
          }).toList(),
        );
  }

  Future<void> block({
    required String uid,
    required String otherId,
    required String otherName,
  }) {
    return _blocks(uid).doc(otherId).set({
      'name': otherName,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> unblock({required String uid, required String otherId}) =>
      _blocks(uid).doc(otherId).delete();

  Future<void> report({
    required String reporterId,
    required String targetType, // 'user' | 'batch'
    required String targetId,
    required ReportReason reason,
    String? comment,
  }) {
    return _fs.collection(FirestorePaths.reports).add({
      'reporterId': reporterId,
      'targetType': targetType,
      'targetId': targetId,
      'reason': reason.name,
      'comment': (comment ?? '').trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
