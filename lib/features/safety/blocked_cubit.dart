import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'safety_service.dart';

/// App-wide list of users the signed-in user has blocked. Feed and map hide
/// their dishes; the Blocked users page lists and unblocks them.
class BlockedCubit extends Cubit<List<BlockedUser>> {
  final SafetyService _service;
  StreamSubscription<List<BlockedUser>>? _sub;
  String? _uid;

  BlockedCubit(this._service) : super(const []);

  Set<String> get ids => state.map((b) => b.id).toSet();

  /// Call whenever the signed-in user changes (null = signed out).
  void bind(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    if (uid == null) {
      emit(const []);
      return;
    }
    _sub = _service.watchBlocked(uid).listen(emit, onError: (_) {});
  }

  Future<void> block(String otherId, String otherName) async {
    final uid = _uid;
    if (uid == null) return;
    await _service.block(uid: uid, otherId: otherId, otherName: otherName);
  }

  Future<void> unblock(String otherId) async {
    final uid = _uid;
    if (uid == null) return;
    await _service.unblock(uid: uid, otherId: otherId);
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
