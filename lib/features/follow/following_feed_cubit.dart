import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/firestore_paths.dart';
import '../../core/services/firestore_service.dart';
import '../batch/data/models/batch_model.dart';
import '../batch/domain/entities/batch_entity.dart';

class FollowingFeedState {
  final bool loading;
  final bool failed;
  final List<BatchEntity> batches;
  const FollowingFeedState({
    this.loading = true,
    this.failed = false,
    this.batches = const [],
  });
}

/// Latest live dishes (planned / cooking / ready) of the sellers the user
/// follows, newest first. Uses the existing sellerId + createdAt index, one
/// small query per seller.
class FollowingFeedCubit extends Cubit<FollowingFeedState> {
  final FirestoreService _fs;
  FollowingFeedCubit(this._fs) : super(const FollowingFeedState());

  static const _perSeller = 6;
  static const _maxSellers = 40;
  static const _live = {
    BatchStatus.planned,
    BatchStatus.cooking,
    BatchStatus.available,
  };

  Future<void> load(Set<String> sellerIds) async {
    if (sellerIds.isEmpty) {
      emit(const FollowingFeedState(loading: false));
      return;
    }
    emit(FollowingFeedState(batches: state.batches));
    try {
      final results = await Future.wait(
        sellerIds.take(_maxSellers).map((id) async {
          final snap = await _fs
              .collection(FirestorePaths.batches)
              .where('sellerId', isEqualTo: id)
              .orderBy('createdAt', descending: true)
              .limit(_perSeller)
              .get();
          return snap.docs.map((d) => BatchModel.fromJson(d.data(), d.id));
        }),
      );
      final all =
          results
              .expand((e) => e)
              .where((b) => _live.contains(b.status) && b.remainingQuantity > 0)
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      emit(FollowingFeedState(loading: false, batches: all.take(60).toList()));
    } catch (_) {
      emit(
        FollowingFeedState(
          loading: false,
          failed: true,
          batches: state.batches,
        ),
      );
    }
  }
}
