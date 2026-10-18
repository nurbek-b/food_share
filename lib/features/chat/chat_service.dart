import 'package:cloud_firestore/cloud_firestore.dart';

import 'dart:io';

import '../../core/services/firestore_service.dart';
import '../../core/services/storage_service.dart';

class ChatMessage {
  final String id;
  final String senderId;
  final String text;
  final String? imageUrl;
  final DateTime? createdAt;
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    this.imageUrl,
    this.createdAt,
  });
}

/// Order chat: `orders/{orderId}/messages`. Only the buyer and seller can
/// read or write (see firestore.rules); max 500 characters per message.
class ChatService {
  static const maxLength = 500;
  final FirestoreService _fs;
  final StorageService _storage;
  ChatService(this._fs, this._storage);

  CollectionReference<Map<String, dynamic>> _col(String orderId) =>
      _fs.collection('orders').doc(orderId).collection('messages');

  Stream<List<ChatMessage>> watch(String orderId) {
    return _col(orderId)
        .orderBy('createdAt', descending: true)
        .limit(200)
        .snapshots()
        .map(
          (s) => s.docs.map((d) {
            final m = d.data();
            final ts = m['createdAt'];
            return ChatMessage(
              id: d.id,
              senderId: m['senderId'] as String? ?? '',
              text: m['text'] as String? ?? '',
              imageUrl: m['imageUrl'] as String?,
              // null while the server timestamp is still pending
              createdAt: ts is Timestamp ? ts.toDate() : null,
            );
          }).toList(),
        );
  }

  String newId(String orderId) => _col(orderId).doc().id;

  /// Idempotent: retrying with the same [messageId] never duplicates.
  /// Throws on failure or after [timeout] so the UI can offer "Повторить".
  Future<void> send({
    required String orderId,
    required String messageId,
    required String senderId,
    String text = '',
    String? imageUrl,
    Duration timeout = const Duration(seconds: 8),
  }) {
    return _col(orderId)
        .doc(messageId)
        .set({
          'senderId': senderId,
          'text': text.trim(),
          'imageUrl': ?imageUrl,
          'createdAt': FieldValue.serverTimestamp(),
        })
        .timeout(timeout);
  }

  /// Uploads [file] to Storage and returns its download URL.
  Future<String> uploadImage({
    required String orderId,
    required String userId,
    required File file,
  }) => _storage.uploadChatImage(file: file, orderId: orderId, userId: userId);
}
