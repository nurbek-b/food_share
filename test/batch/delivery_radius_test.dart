import 'package:flutter_test/flutter_test.dart';
import 'package:food_share/features/batch/presentation/widgets/delivery_section.dart';

void main() {
  test('radius is typed in metres and stored in km', () {
    expect(parseDeliveryRadius('2000'), 2.0);
    expect(parseDeliveryRadius('850'), 0.85);
    expect(parseDeliveryRadius(''), isNull);
    expect(parseDeliveryRadius('abc'), isNull);
  });

  test('valid range is 100 m .. 30 000 m', () {
    expect(isDeliveryRadiusValid('99'), isFalse);
    expect(isDeliveryRadiusValid('100'), isTrue);
    expect(isDeliveryRadiusValid('30000'), isTrue);
    expect(isDeliveryRadiusValid('30001'), isFalse);
    expect(isDeliveryRadiusValid(''), isFalse);
  });

  test('stored km are shown back in metres', () {
    expect(formatDeliveryRadius(2), '2000');
    expect(formatDeliveryRadius(0.85), '850');
    expect(formatDeliveryRadius(null), '');
  });

  test('fee: empty means free, digits only otherwise', () {
    expect(parseDeliveryFee(''), 0);
    expect(parseDeliveryFee('50'), 50);
    expect(isDeliveryFeeValid(''), isTrue);
    expect(isDeliveryFeeValid('10000'), isFalse);
  });
}
