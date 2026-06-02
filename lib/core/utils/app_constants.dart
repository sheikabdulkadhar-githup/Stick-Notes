class AppConstants {
  // App Info
  static const String appName = 'Sticky Notes';
  static const String appVersion = '1.0.0';

  // Note Limits
  static const int maxNotesPerScreen = 20;
  static const int maxNoteLength = 500;

  // Animation Durations
  static const Duration animationShort = Duration(milliseconds: 200);
  static const Duration animationMedium = Duration(milliseconds: 400);
  static const Duration animationLong = Duration(milliseconds: 600);

  // Grid Settings
  static const int gridCrossAxisCount = 2;
  static const double gridChildAspectRatio = 1.0;

  // SnackBar
  static const Duration snackBarDuration = Duration(seconds: 3);
  static const double snackBarPadding = 15.0;
}
