import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/firestore_paths.dart';
import '../../core/services/firestore_service.dart';

class FavoriteSeller {
  final String id;
  final String name;
  const FavoriteSeller(this.id, this.name);
}

/// Sellers the signed-in user follows: `users/{me}/favorites/{sellerId}`.
class FavoritesCubit extends Cubit<List<FavoriteSeller>> {
  final FirestoreService _fs;
  StreamSubscription<List<FavoriteSeller>>? _sub;
  String? _uid;

  FavoritesCubit(this._fs) : super(const []);

  bool isFavorite(String sellerId) => state.any((f) => f.id == sellerId);

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _fs.collection(FirestorePaths.users).doc(uid).collection('favorites');

  void bind(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    if (uid == null) {
      emit(const []);
      return;
    }
    _sub = _col(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (s) => s.docs
              .map(
                (d) => FavoriteSeller(d.id, d.data()['name'] as String? ?? ''),
              )
              .toList(),
        )
        .listen(emit, onError: (_) {});
  }

  Future<void> toggle(String sellerId, String name) async {
    final uid = _uid;
    if (uid == null) return;
    final ref = _col(uid).doc(sellerId);
    if (isFavorite(sellerId)) {
      await ref.delete();
    } else {
      await ref.set({'name': name, 'createdAt': FieldValue.serverTimestamp()});
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
