import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_share/l10n/app_localizations.dart';
import 'package:food_share/main.dart';

void main() {
  test('Russian is the default locale', () {
    expect(resolveAppLocale(null), const Locale('ru'));
    expect(resolveAppLocale(const [Locale('en')]), const Locale('ru'));
  });

  test('Kyrgyz is selected for a Kyrgyz device locale', () {
    expect(resolveAppLocale(const [Locale('ky')]), const Locale('ky'));
  });

  test('Russian and Kyrgyz catalogs load translated labels', () async {
    final russian = await AppLocalizations.delegate.load(const Locale('ru'));
    final kyrgyz = await AppLocalizations.delegate.load(const Locale('ky'));

    expect(russian.feed, 'Лента');
    expect(kyrgyz.feed, 'Тасма');
  });
}
