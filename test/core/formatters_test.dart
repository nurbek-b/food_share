import 'package:flutter_test/flutter_test.dart';
import 'package:food_share/core/utils/formatters.dart';

void main() {
  test('formatSom groups thousands and appends сом', () {
    expect(formatSom(250), '250 сом');
    expect(formatSom(1250.4), '1 250 сом');
  });

  test('formatCountdown clamps at zero', () {
    expect(formatCountdown(const Duration(minutes: 9, seconds: 5)), '09:05');
    expect(formatCountdown(const Duration(seconds: -4)), '00:00');
  });
}
