part of 'batch_detail_bloc.dart';

class BatchDetailState extends Equatable {
  final BatchEntity? batch;
  final List<CommentEntity> comments;
  final bool isLikedByMe;
  final bool isSubmittingComment;
  final String? errorMessage;

  const BatchDetailState({
    this.batch,
    this.comments = const [],
    this.isLikedByMe = false,
    this.isSubmittingComment = false,
    this.errorMessage,
  });

  BatchDetailState copyWith({
    BatchEntity? batch,
    List<CommentEntity>? comments,
    bool? isLikedByMe,
    bool? isSubmittingComment,
    String? errorMessage,
    bool clearError = false,
  }) {
    return BatchDetailState(
      batch: batch ?? this.batch,
      comments: comments ?? this.comments,
      isLikedByMe: isLikedByMe ?? this.isLikedByMe,
      isSubmittingComment: isSubmittingComment ?? this.isSubmittingComment,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    batch,
    comments,
    isLikedByMe,
    isSubmittingComment,
    errorMessage,
  ];
}
