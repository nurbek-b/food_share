import 'package:equatable/equatable.dart';

class CommentEntity extends Equatable {
  final String id;
  final String batchId;
  final String authorId;
  final String authorName;
  final String? authorPhotoUrl;
  final String text;
  final DateTime createdAt;

  const CommentEntity({
    required this.id,
    required this.batchId,
    required this.authorId,
    required this.authorName,
    this.authorPhotoUrl,
    required this.text,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    batchId,
    authorId,
    authorName,
    authorPhotoUrl,
    text,
    createdAt,
  ];
}
