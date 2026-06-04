import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/localization/app_localizations.dart';
import 'core/localization/locale_providers.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_providers.dart';
import 'features/auth/presentation/screens/splash_screen.dart';

class AiProductivityApp extends ConsumerWidget {
  const AiProductivityApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeModeAsync = ref.watch(themeModeProvider);
    final localeAsync = ref.watch(localeProvider);

    return themeModeAsync.when(
      loading: () => _buildApp(
        themeMode: ThemeMode.system,
        locale: AppLocalizations.english,
      ),
      error: (_, _) => _buildApp(
        themeMode: ThemeMode.system,
        locale: AppLocalizations.english,
      ),
      data: (themeMode) => localeAsync.when(
        loading: () => _buildApp(
          themeMode: themeMode,
          locale: AppLocalizations.english,
        ),
        error: (_, _) => _buildApp(
          themeMode: themeMode,
          locale: AppLocalizations.english,
        ),
        data: (locale) => _buildApp(themeMode: themeMode, locale: locale),
      ),
    );
  }

  Widget _buildApp({required ThemeMode themeMode, required Locale locale}) {
    return MaterialApp(
      title: 'AI Productivity',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(locale),
      darkTheme: AppTheme.dark(locale),
      themeMode: themeMode,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      localeResolutionCallback: (deviceLocale, supportedLocales) {
        if (deviceLocale == null) return locale;
        for (final supported in supportedLocales) {
          if (supported.languageCode == deviceLocale.languageCode) {
            return supported;
          }
        }
        return locale;
      },
      home: const SplashScreen(),
    );
  }
}
