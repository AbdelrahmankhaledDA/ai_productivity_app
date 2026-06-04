class UserProfile {
  const UserProfile({
    required this.userId,
    required this.displayName,
    this.avatarUrl,
    this.locale = 'en',
    this.themeMode = 'system',
  });

  final String userId;
  final String displayName;
  final String? avatarUrl;
  final String locale;
  final String themeMode;
}
