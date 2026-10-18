import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/comment_entity.dart';

class CommentModel extends CommentEntity {
  const CommentModel({
    required super.id,
    required super.batchId,
    required super.authorId,
    required super.authorName,
    super.authorPhotoUrl,
    required super.text,
    required super.createdAt,
  });

  factory CommentModel.fromJson(
    Map<String, dynamic> json,
    String id,
    String batchId,
  ) {
    final raw = json['createdAt'];
    return CommentModel(
      id: id,
      batchId: batchId,
      authorId: json['authorId'] as String? ?? '',
      authorName: json['authorName'] as String? ?? 'Neighbour',
      authorPhotoUrl: json['authorPhotoUrl'] as String?,
      text: json['text'] as String? ?? '',
      createdAt: raw is Timestamp ? raw.toDate() : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'authorId': authorId,
      'authorName': authorName,
      'authorPhotoUrl': authorPhotoUrl,
      'text': text,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
