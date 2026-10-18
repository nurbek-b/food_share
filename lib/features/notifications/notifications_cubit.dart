import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/firestore_paths.dart';
import '../../core/services/firestore_service.dart';

class AppNotification {
  final String id;
  final String type;
  final String orderId;
  final String batchTitle;
  final String body;
  final bool read;
  final DateTime? createdAt;

  const AppNotification({
    required this.id,
    required this.type,
    required this.orderId,
    required this.batchTitle,
    this.body = '',
    required this.read,
    this.createdAt,
  });

  factory AppNotification.fromDoc(
    QueryDocumentSnapshot<Map<String, dynamic>> d,
  ) {
    final m = d.data();
    final ts = m['createdAt'];
    return AppNotification(
      id: d.id,
      type: m['type'] as String? ?? '',
      orderId: m['orderId'] as String? ?? '',
      batchTitle: m['batchTitle'] as String? ?? '',
      body: m['body'] as String? ?? '',
      read: m['read'] as bool? ?? false,
      createdAt: ts is Timestamp ? ts.toDate() : null,
    );
  }
}

/// Live list of the signed-in user's in-app notifications (written by Cloud
/// Functions on every order transition).
class NotificationsCubit extends Cubit<List<AppNotification>> {
  final FirestoreService _fs;
  StreamSubscription<List<AppNotification>>? _sub;
  String? _uid;

  NotificationsCubit(this._fs) : super(const []);

  int get unread => state.where((n) => !n.read).length;

  void bind(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    if (uid == null) {
      emit(const []);
      return;
    }
    _sub = _fs
        .collection(FirestorePaths.notifications)
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((s) => s.docs.map(AppNotification.fromDoc).toList())
        .listen(emit, onError: (_) {});
  }

  Future<void> markRead(String id) => _fs
      .collection(FirestorePaths.notifications)
      .doc(id)
      .update({'read': true});

  Future<void> markAllRead() async {
    final batch = _fs.batch();
    for (final n in state.where((n) => !n.read)) {
      batch.update(_fs.collection(FirestorePaths.notifications).doc(n.id), {
        'read': true,
      });
    }
    await batch.commit();
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
