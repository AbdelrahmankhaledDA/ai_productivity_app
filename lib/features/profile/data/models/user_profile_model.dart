import '../../domain/entities/user_profile.dart';

class UserProfileModel {
  const UserProfileModel({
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

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      userId: json['user_id'] as String,
      displayName: json['display_name'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String?,
      locale: json['locale'] as String? ?? 'en',
      themeMode: json['theme_mode'] as String? ?? 'system',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'display_name': displayName,
      'avatar_url': avatarUrl,
      'locale': locale,
      'theme_mode': themeMode,
    };
  }

  UserProfile toEntity() => UserProfile(
        userId: userId,
        displayName: displayName,
        avatarUrl: avatarUrl,
        locale: locale,
        themeMode: themeMode,
      );
}
