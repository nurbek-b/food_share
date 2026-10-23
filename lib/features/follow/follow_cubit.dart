import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/firestore_paths.dart';
import '../../core/services/firestore_service.dart';

class FollowedSeller {
  final String id;
  final String name;
  const FollowedSeller(this.id, this.name);
}

/// Sellers the signed-in user follows: `follows/{me}_{sellerId}`.
/// Anyone can follow anyone except themselves (also enforced by the rules).
class FollowCubit extends Cubit<List<FollowedSeller>> {
  final FirestoreService _fs;
  StreamSubscription<List<FollowedSeller>>? _sub;
  String? _uid;

  FollowCubit(this._fs) : super(const []);

  bool isFollowing(String sellerId) => state.any((f) => f.id == sellerId);

  Set<String> get followedIds => state.map((f) => f.id).toSet();

  CollectionReference<Map<String, dynamic>> get _col =>
      _fs.collection(FirestorePaths.follows);

  void bind(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    if (uid == null) {
      emit(const []);
      return;
    }
    _sub = _col
        .where('followerId', isEqualTo: uid)
        .snapshots()
        .map((s) {
          final docs = [...s.docs]
            ..sort((a, b) {
              final ta = a.data()['createdAt'] as Timestamp?;
              final tb = b.data()['createdAt'] as Timestamp?;
              return (tb?.millisecondsSinceEpoch ?? 1 << 50).compareTo(
                ta?.millisecondsSinceEpoch ?? 1 << 50,
              );
            });
          return docs
              .map(
                (d) => FollowedSeller(
                  d.data()['sellerId'] as String? ?? '',
                  d.data()['sellerName'] as String? ?? '',
                ),
              )
              .toList();
        })
        .listen(emit, onError: (_) {});
  }

  /// Follows or unfollows. Returns false when it was refused (own profile or
  /// signed out).
  Future<bool> toggle(String sellerId, String sellerName) async {
    final uid = _uid;
    if (uid == null || uid == sellerId) return false;
    final ref = _col.doc('${uid}_$sellerId');
    if (isFollowing(sellerId)) {
      await ref.delete();
    } else {
      await ref.set({
        'followerId': uid,
        'sellerId': sellerId,
        'sellerName': sellerName,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    return true;
  }

  /// Followers of [sellerId], and whether the signed-in user is one of them
  /// (so the page can adjust the number locally after a tap).
  Future<(int total, bool includesMe)> followersInfo(String sellerId) async {
    final total =
        (await _col.where('sellerId', isEqualTo: sellerId).count().get())
            .count ??
        0;
    final uid = _uid;
    final mine = uid == null ? null : await _col.doc('${uid}_$sellerId').get();
    return (total, mine?.exists ?? false);
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
