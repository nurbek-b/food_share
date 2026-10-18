import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

import '../../core/services/firestore_service.dart';

class Review {
  final String id;
  final String buyerName;
  final String batchTitle;
  final int rating;
  final String comment;
  final DateTime? createdAt;

  const Review({
    required this.id,
    required this.buyerName,
    required this.batchTitle,
    required this.rating,
    required this.comment,
    this.createdAt,
  });
}

/// Reviews are created by the `submitReview` Cloud Function (one per
/// completed order); the client only reads them.
class ReviewService {
  final FirestoreService _fs;
  final FirebaseFunctions _functions;
  ReviewService(this._fs, this._functions);

  Stream<List<Review>> watchForSeller(String sellerId) {
    return _fs
        .collection('reviews')
        .where('sellerId', isEqualTo: sellerId)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map(
          (s) => s.docs.map((d) {
            final m = d.data();
            final ts = m['createdAt'];
            return Review(
              id: d.id,
              buyerName: m['buyerName'] as String? ?? '',
              batchTitle: m['batchTitle'] as String? ?? '',
              rating: (m['rating'] as num?)?.toInt() ?? 0,
              comment: m['comment'] as String? ?? '',
              createdAt: ts is Timestamp ? ts.toDate() : null,
            );
          }).toList(),
        );
  }

  Future<bool> hasReviewed(String orderId) async {
    final snap = await _fs.collection('reviews').doc(orderId).get();
    return snap.exists;
  }

  Future<void> submit({
    required String orderId,
    required int rating,
    String? comment,
  }) async {
    await _functions.httpsCallable('submitReview').call({
      'orderId': orderId,
      'rating': rating,
      'comment': comment ?? '',
    });
  }
}
