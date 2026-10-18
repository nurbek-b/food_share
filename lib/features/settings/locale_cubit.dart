import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/errors/error_mapper.dart';

/// User-chosen app language. `null` = follow the phone (ru by default).
class LocaleCubit extends Cubit<Locale?> {
  static const _key = 'app_locale';
  LocaleCubit() : super(null);

  Future<void> load() async {
    try {
      final code = (await SharedPreferences.getInstance()).getString(_key);
      if (code == 'ru' || code == 'ky') {
        ErrorMapper.localeOverride = Locale(code!);
        emit(Locale(code));
      }
    } catch (_) {}
  }

  Future<void> set(Locale locale) async {
    ErrorMapper.localeOverride = locale;
    emit(locale);
    try {
      await (await SharedPreferences.getInstance()).setString(
        _key,
        locale.languageCode,
      );
    } catch (_) {}
  }
}
