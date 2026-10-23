import 'package:flutter_test/flutter_test.dart';
import 'package:food_share/l10n/app_localizations_ru.dart';
import 'package:food_share/l10n/localized_labels.dart';

void main() {
  final l10n = AppLocalizationsRu();

  test('below one kilometre is shown in metres', () {
    expect(formatDistance(l10n, 850), '850 м');
    expect(formatDistance(l10n, 100), '100 м');
    expect(formatDistance(l10n, 999.4), '999 м');
  });

  test('from one kilometre on it is shown in km', () {
    expect(formatDistance(l10n, 1000), '1 км');
    expect(formatDistance(l10n, 3000), '3 км');
    expect(formatDistance(l10n, 2500), '2,5 км');
    expect(formatDistance(l10n, 12000), '12 км');
  });
}
