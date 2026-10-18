import 'package:cloud_firestore/cloud_firestore.dart';

class LikeModel {
  final String userId;
  final String batchId;
  final DateTime createdAt;

  const LikeModel({
    required this.userId,
    required this.batchId,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'batchId': batchId,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
