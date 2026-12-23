class AppConstants {
  AppConstants._();

  // App Metadata
  static const String appName = 'Medicine Reminder';

  // Layout Spacing & Paddings
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;
  static const double paddingXL = 32.0;

  // Border Radii
  static const double radiusS = 8.0;
  static const double radiusM = 18.0;
  static const double radiusL = 24.0;
  static const double radiusXL = 32.0;

  // Icon & Image Sizes
  static const double iconSizeS = 18.0;
  static const double iconSizeM = 24.0;
  static const double iconSizeL = 32.0;

  // Database Configurations
  static const String databaseName = 'medicine_reminder.db';
  static const int databaseVersion = 4;

  // Database Table Names
  static const String tableMedicines = 'medicines';
  static const String tableHistory = 'history';

  // Notification Channel Settings
  static const String notificationChannelId = 'medicine_reminders';
  static const String notificationChannelName = 'Medicine Reminders';
  static const String notificationChannelDescription = 'Notifications for scheduled medicine times';
}
