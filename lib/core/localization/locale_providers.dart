import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../constants/app_strings.dart';
import '../database/hive_service.dart';
import '../utils/injection.dart';
import 'app_localizations.dart';

part 'locale_providers.g.dart';

@riverpod
class LocaleNotifier extends _$LocaleNotifier {
  @override
  Future<Locale> build() async {
    return _readStoredLocale();
  }

  Future<void> setLocale(Locale locale) async {
    final normalized = _normalize(locale);
    state = AsyncData(normalized);
    await _persistLocale(normalized);
  }

  Future<void> toggleLanguage() async {
    final current = await future;
    final next = current.languageCode == AppLocalizations.arabic.languageCode
        ? AppLocalizations.english
        : AppLocalizations.arabic;
    await setLocale(next);
  }

  Future<Locale> _readStoredLocale() async {
    final stored = await sl<HiveService>().get<String>(
      boxName: AppStrings.hiveBoxName,
      key: AppStrings.localeKey,
    );
    return _parseLocale(stored) ?? AppLocalizations.english;
  }

  Future<void> _persistLocale(Locale locale) async {
    await sl<HiveService>().put<String>(
      boxName: AppStrings.hiveBoxName,
      key: AppStrings.localeKey,
      value: locale.languageCode,
    );
  }

  Locale _normalize(Locale locale) {
    if (locale.languageCode == AppLocalizations.arabic.languageCode) {
      return AppLocalizations.arabic;
    }
    return AppLocalizations.english;
  }

  Locale? _parseLocale(String? raw) {
    return switch (raw) {
      'ar' => AppLocalizations.arabic,
      'en' => AppLocalizations.english,
      _ => null,
    };
  }
}
