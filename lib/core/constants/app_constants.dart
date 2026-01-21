class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'PTmate';
  static const String appVersion = '1.0.0';

  // Hive Box Names
  static const String userBox = 'user_box';
  static const String membersBox = 'members_box';
  static const String exercisesBox = 'exercises_box';
  static const String schedulesCache = 'schedules_cache';
  static const String settingsBox = 'settings_box';

  // Invite Code
  static const int inviteCodeLength = 6;
  static const int inviteCodeValidDays = 7;

  // Session
  static const int defaultSessionDuration = 60; // minutes

  // Pagination
  static const int defaultPageSize = 20;

  // Image
  static const int maxImageSizeMB = 5;
  static const double imageCompressionQuality = 0.8;
}
