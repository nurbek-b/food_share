import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// User-chosen appearance: system (default), light or dark.
class ThemeCubit extends Cubit<ThemeMode> {
  static const _key = 'theme_mode';
  ThemeCubit() : super(ThemeMode.system);

  Future<void> load() async {
    try {
      final v = (await SharedPreferences.getInstance()).getString(_key);
      final mode = ThemeMode.values.where((m) => m.name == v);
      if (mode.isNotEmpty) emit(mode.first);
    } catch (_) {}
  }

  Future<void> set(ThemeMode mode) async {
    emit(mode);
    try {
      await (await SharedPreferences.getInstance()).setString(_key, mode.name);
    } catch (_) {}
  }
}
