import 'package:flutter_test/flutter_test.dart';
import 'package:food_share/core/utils/phone_mask.dart';
import 'package:food_share/core/utils/validators.dart';

TextEditingValue v(String t) => TextEditingValue(text: t);

void main() {
  group('PhoneMaskFormatter.format', () {
    test('builds (555) 12 34 56 step by step', () {
      expect(PhoneMaskFormatter.format(''), '');
      expect(PhoneMaskFormatter.format('5'), '(5');
      expect(PhoneMaskFormatter.format('555'), '(555)');
      expect(PhoneMaskFormatter.format('5551'), '(555) 1');
      expect(PhoneMaskFormatter.format('55512'), '(555) 12');
      expect(PhoneMaskFormatter.format('555123'), '(555) 12 3');
      expect(PhoneMaskFormatter.format('555123456'), '(555) 12 34 56');
    });

    test('ignores non-digits and extra digits', () {
      expect(
        PhoneMaskFormatter.format('+996 555-12-34-56-7'),
        '(996) 55 51 23',
      );
      expect(PhoneMaskFormatter.format('5551234567890'), '(555) 12 34 56');
    });
  });

  group('PhoneMaskFormatter as input formatter', () {
    const f = PhoneMaskFormatter();

    test('typing a digit reformats the text', () {
      expect(f.formatEditUpdate(v('(555)'), v('(555) 1')).text, '(555) 1');
      expect(f.formatEditUpdate(v(''), v('5')).text, '(5');
    });

    test('backspace over a separator removes the previous digit', () {
      final out = f.formatEditUpdate(v('(555) '), v('(555)'));
      expect(out.text, '(55');
    });

    test('regular backspace removes one digit', () {
      final out = f.formatEditUpdate(v('(555) 12'), v('(555) 1'));
      expect(out.text, '(555) 1');
    });
  });

  test('masked value still validates and converts to E.164', () {
    expect(Validators.phoneLocal('(555) 12 34 56'), isNull);
    expect(Validators.toE164('(555) 12 34 56'), '+996555123456');
  });
}
