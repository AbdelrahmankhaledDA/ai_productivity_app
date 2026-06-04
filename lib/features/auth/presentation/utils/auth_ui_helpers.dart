import 'package:flutter/material.dart';

import '../../../../core/utils/custom_exceptions.dart';
import '../../../../core/localization/app_localizations.dart';

void showAuthErrorSnackBar(BuildContext context, Object error) {
  final l10n = context.l10n;
  final message = switch (error) {
    AuthException(:final message) => message,
    NetworkException(:final message) => message,
    DatabaseException(:final message) => message,
    _ => l10n.errorGeneric,
  };

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
}

Route<T> fadeRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation, child: child);
    },
    transitionDuration: const Duration(milliseconds: 420),
  );
}
