import 'package:flutter_test/flutter_test.dart';
import 'package:food_share/features/batch/domain/entities/batch_entity.dart';

BatchEntity batch(BatchStatus status, {int remaining = 5}) => BatchEntity(
  id: 'b',
  sellerId: 's',
  sellerName: 'S',
  title: 'Плов',
  description: '',
  imageUrls: const [],
  price: 250,
  totalQuantity: 5,
  remainingQuantity: remaining,
  reservedQuantity: 0,
  soldQuantity: 0,
  status: status,
  category: 'main',
  cookedAt: DateTime(2026, 10, 15),
  availabilityTime: DateTime(2026, 10, 15),
  latitude: 0,
  longitude: 0,
  geohash: '',
  createdAt: DateTime(2026, 10, 15),
);

void main() {
  group('BatchEntity ordering rules', () {
    test('an available dish with stock can be ordered', () {
      expect(batch(BatchStatus.available).isOrderable, isTrue);
    });

    test('a paused dish cannot be ordered', () {
      expect(batch(BatchStatus.paused).isOrderable, isFalse);
    });

    test('a sold-out dish cannot be ordered', () {
      expect(batch(BatchStatus.available, remaining: 0).isOrderable, isFalse);
      expect(batch(BatchStatus.soldOut).isOrderable, isFalse);
    });

    test('withEdits changes only editable fields', () {
      final b = batch(
        BatchStatus.available,
      ).withEdits(title: 'Манты', price: 300);
      expect(b.title, 'Манты');
      expect(b.price, 300);
      expect(b.totalQuantity, 5);
      expect(b.status, BatchStatus.available);
    });
  });
}
