import 'package:flutter_test/flutter_test.dart';
import 'package:food_share/core/utils/validators.dart';

void main() {
  group('phoneLocal', () {
    test('accepts 9 digits not starting with 0', () {
      expect(Validators.phoneLocal('555123456'), isNull);
      expect(Validators.phoneLocal('555 123 456'), isNull);
    });
    test('rejects bad shapes', () {
      expect(Validators.phoneLocal('055123456'), ValidationError.phoneFormat);
      expect(Validators.phoneLocal('55512345'), ValidationError.phoneFormat);
      expect(Validators.phoneLocal('5551234567'), ValidationError.phoneFormat);
      expect(Validators.phoneLocal('abc123456'), ValidationError.phoneFormat);
      expect(Validators.phoneLocal(''), ValidationError.phoneFormat);
    });
    test('toE164 prefixes +996', () {
      expect(Validators.toE164('555 123 456'), '+996555123456');
    });
  });

  group('smsCode', () {
    test('needs exactly 6 digits', () {
      expect(Validators.smsCode('123456'), isNull);
      expect(Validators.smsCode('12345'), ValidationError.codeLength);
      expect(Validators.smsCode('1234567'), ValidationError.codeLength);
      expect(Validators.smsCode('12a456'), ValidationError.codeLength);
    });
  });

  group('personName', () {
    test('2-40 letters, spaces and dashes', () {
      expect(Validators.personName('Айжан'), isNull);
      expect(Validators.personName('Анна-Мария'), isNull);
      expect(Validators.personName('Д'), ValidationError.nameLength);
      expect(Validators.personName('A1'), ValidationError.nameLength);
      expect(Validators.personName('а' * 41), ValidationError.nameLength);
    });
  });

  group('dish fields', () {
    test('title 3-60', () {
      expect(Validators.dishTitle('Пл'), ValidationError.titleLength);
      expect(Validators.dishTitle('Плов'), isNull);
      expect(Validators.dishTitle('а' * 61), ValidationError.titleLength);
    });
    test('price and portions: whole number >= 1, no upper limit', () {
      expect(Validators.price('250'), isNull);
      expect(Validators.price('999999999'), isNull);
      expect(Validators.price('0'), ValidationError.priceInvalid);
      expect(Validators.price('2.5'), ValidationError.priceInvalid);
      expect(Validators.price(''), ValidationError.priceInvalid);
      expect(Validators.portions('1'), isNull);
      expect(Validators.portions('0'), ValidationError.portionsInvalid);
    });
    test('required and optional text', () {
      expect(Validators.requiredText('  '), ValidationError.required);
      expect(Validators.requiredText('a' * 501), ValidationError.tooLong);
      expect(Validators.optionalText('', maxLength: 200), isNull);
      expect(
        Validators.optionalText('a' * 201, maxLength: 200),
        ValidationError.tooLong,
      );
    });
  });
}
