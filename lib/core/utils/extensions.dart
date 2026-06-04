extension StringExtensions on String {
  bool get isNotBlank => trim().isNotEmpty;
}

extension DateTimeExtensions on DateTime {
  String toIsoDate() => toIso8601String().split('T').first;
}
