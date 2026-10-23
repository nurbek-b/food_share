import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/analytics_service.dart';
import '../../domain/entities/batch_entity.dart';
import '../../domain/entities/comment_entity.dart';
import '../../domain/usecases/batch_usecases.dart';

part 'batch_detail_event.dart';
part 'batch_detail_state.dart';

/// Owns three live subscriptions for one batch: the batch doc itself
/// (stock/status), its comments, and whether the current viewer has liked
/// it. All three are cancelled together in [close] — this bloc is
/// per-screen (factory-registered), so a fresh instance is created each
/// time a batch detail page opens.
class BatchDetailBloc extends Bloc<BatchDetailEvent, BatchDetailState> {
  final WatchBatch watchBatch;
  final WatchComments watchComments;
  final AddComment addComment;
  final ToggleLike toggleLike;
  final BatchRepositoryLikeWatcher likeWatcher;

  StreamSubscription? _batchSub;
  StreamSubscription? _commentsSub;
  StreamSubscription? _likeSub;

  BatchDetailBloc({
    required this.watchBatch,
    required this.watchComments,
    required this.addComment,
    required this.toggleLike,
    required this.likeWatcher,
  }) : super(const BatchDetailState()) {
    on<BatchDetailStarted>(_onStarted);
    on<BatchCommentSubmitted>(_onCommentSubmitted);
    on<BatchLikeToggled>(_onLikeToggled);
    on<_BatchUpdated>((e, emit) => emit(state.copyWith(batch: e.batch)));
    on<_CommentsUpdated>(
      (e, emit) => emit(state.copyWith(comments: e.comments)),
    );
    on<_LikeStatusUpdated>(
      (e, emit) => emit(state.copyWith(isLikedByMe: e.isLiked)),
    );
    on<_BatchErrorReceived>(
      (e, emit) => emit(state.copyWith(errorMessage: e.message)),
    );
  }

  void _onStarted(BatchDetailStarted event, Emitter<BatchDetailState> emit) {
    Analytics.event(AnalyticsEvents.dishOpened, {'batch_id': event.batchId});
    _batchSub?.cancel();
    _commentsSub?.cancel();
    _likeSub?.cancel();

    _batchSub = watchBatch(event.batchId).listen((result) {
      result.fold(
        (failure) => add(_BatchErrorReceived(failure.message)),
        (batch) => add(_BatchUpdated(batch)),
      );
    });
    _commentsSub = watchComments(event.batchId).listen((result) {
      result.fold(
        (failure) => add(_BatchErrorReceived(failure.message)),
        (comments) => add(_CommentsUpdated(comments)),
      );
    });
    if (event.currentUserId != null) {
      _likeSub = likeWatcher
          .watch(batchId: event.batchId, userId: event.currentUserId!)
          .listen((isLiked) => add(_LikeStatusUpdated(isLiked)));
    }
  }

  Future<void> _onCommentSubmitted(
    BatchCommentSubmitted event,
    Emitter<BatchDetailState> emit,
  ) async {
    final batch = state.batch;
    if (batch == null) return;
    emit(state.copyWith(isSubmittingComment: true, clearError: true));
    final result = await addComment(
      batchId: batch.id,
      text: event.text,
      authorId: event.authorId,
      authorName: event.authorName,
      authorPhotoUrl: event.authorPhotoUrl,
    );
    if (result.isRight()) {
      Analytics.event(AnalyticsEvents.dishCommentAdded, {'batch_id': batch.id});
    }
    result.fold(
      (failure) => emit(
        state.copyWith(
          isSubmittingComment: false,
          errorMessage: failure.message,
        ),
      ),
      (_) => emit(state.copyWith(isSubmittingComment: false)),
    );
  }

  Future<void> _onLikeToggled(
    BatchLikeToggled event,
    Emitter<BatchDetailState> emit,
  ) async {
    final batch = state.batch;
    if (batch == null) return;
    Analytics.event(AnalyticsEvents.dishLikeToggled, {'batch_id': batch.id});
    await toggleLike(batchId: batch.id, userId: event.userId);
  }

  @override
  Future<void> close() {
    _batchSub?.cancel();
    _commentsSub?.cancel();
    _likeSub?.cancel();
    return super.close();
  }
}

class _BatchUpdated extends BatchDetailEvent {
  final BatchEntity batch;
  const _BatchUpdated(this.batch);
  @override
  List<Object?> get props => [batch];
}

class _CommentsUpdated extends BatchDetailEvent {
  final List<CommentEntity> comments;
  const _CommentsUpdated(this.comments);
  @override
  List<Object?> get props => [comments];
}

class _LikeStatusUpdated extends BatchDetailEvent {
  final bool isLiked;
  const _LikeStatusUpdated(this.isLiked);
  @override
  List<Object?> get props => [isLiked];
}

class _BatchErrorReceived extends BatchDetailEvent {
  final String message;
  const _BatchErrorReceived(this.message);
  @override
  List<Object?> get props => [message];
}
