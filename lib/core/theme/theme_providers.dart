import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../constants/app_strings.dart';
import '../database/hive_service.dart';
import '../utils/injection.dart';

part 'theme_providers.g.dart';

@riverpod
class ThemeModeNotifier extends _$ThemeModeNotifier {
  @override
  Future<ThemeMode> build() async {
    return _readStoredThemeMode();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = AsyncData(mode);
    await _persistThemeMode(mode);
  }

  Future<void> toggleDarkLight() async {
    final current = await future;
    final next = current == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(next);
  }

  Future<ThemeMode> _readStoredThemeMode() async {
    final stored = await sl<HiveService>().get<String>(
      boxName: AppStrings.hiveBoxName,
      key: AppStrings.themeModeKey,
    );
    return _parseThemeMode(stored) ?? ThemeMode.system;
  }

  Future<void> _persistThemeMode(ThemeMode mode) async {
    await sl<HiveService>().put<String>(
      boxName: AppStrings.hiveBoxName,
      key: AppStrings.themeModeKey,
      value: _encodeThemeMode(mode),
    );
  }

  ThemeMode? _parseThemeMode(String? raw) {
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => null,
    };
  }

  String _encodeThemeMode(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
  }
}
