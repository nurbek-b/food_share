part of 'batch_detail_bloc.dart';

sealed class BatchDetailEvent extends Equatable {
  const BatchDetailEvent();
  @override
  List<Object?> get props => [];
}

class BatchDetailStarted extends BatchDetailEvent {
  final String batchId;
  final String? currentUserId;
  const BatchDetailStarted(this.batchId, {this.currentUserId});
  @override
  List<Object?> get props => [batchId, currentUserId];
}

class BatchCommentSubmitted extends BatchDetailEvent {
  final String text;
  final String authorId;
  final String authorName;
  final String? authorPhotoUrl;

  const BatchCommentSubmitted({
    required this.text,
    required this.authorId,
    required this.authorName,
    this.authorPhotoUrl,
  });

  @override
  List<Object?> get props => [text, authorId, authorName, authorPhotoUrl];
}

class BatchLikeToggled extends BatchDetailEvent {
  final String userId;
  const BatchLikeToggled(this.userId);
  @override
  List<Object?> get props => [userId];
}
