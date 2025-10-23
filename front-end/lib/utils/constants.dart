/// App Constants
class AppConstants {
  // Spacing
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingExtraLarge = 32.0;

  // Border Radius
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 10.0;
  static const double radiusLarge = 15.0;
  static const double radiusCircular = 30.0;

  // Icon Sizes
  static const double iconSmall = 16.0;
  static const double iconMedium = 24.0;
  static const double iconLarge = 32.0;

  // Avatar Sizes
  static const double avatarSmall = 40.0;
  static const double avatarMedium = 60.0;
  static const double avatarLarge = 100.0;
  static const double avatarExtraLarge = 115.0;

  // Button Heights
  static const double buttonHeightSmall = 40.0;
  static const double buttonHeightMedium = 48.0;
  static const double buttonHeightLarge = 56.0;

  // Card Heights
  static const double cardHeightSmall = 60.0;
  static const double cardHeightMedium = 80.0;
  static const double cardHeightLarge = 100.0;

  // Animation Durations
  static const Duration animationShort = Duration(milliseconds: 200);
  static const Duration animationMedium = Duration(milliseconds: 300);
  static const Duration animationLong = Duration(milliseconds: 500);

  // Days of Week
  static const List<String> daysOfWeek = [
    'MO',
    'TU',
    'WE',
    'TH',
    'FR',
    'SA',
    'SU'
  ];
  static const List<String> daysOfWeekFull = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday'
  ];

  // User Roles
  static const String roleAdmin = 'ADMIN';
  static const String roleReceptionist = 'RECEPTIONIST';
  static const String roleTechnician = 'TECHNICIAN';

  // Appointment Status
  static const String statusPending = 'PENDING';
  static const String statusConfirmed = 'CONFIRMED';
  static const String statusCheckedIn = 'CHECKED_IN';
  static const String statusInProgress = 'IN_PROGRESS';
  static const String statusCompleted = 'COMPLETED';
  static const String statusCancelled = 'CANCELLED';
  static const String statusNoShow = 'NO_SHOW';

  // Payment Methods
  static const String paymentCash = 'CASH';
  static const String paymentCard = 'CARD';
  static const String paymentTransfer = 'TRANSFER';

  // Default Images
  static const String defaultAvatar =
      'https://i.postimg.cc/0jqKB6mS/Profile-Image.png';
  static const String defaultLogo =
      'https://i.postimg.cc/nz0YBQcH/Logo-light.png';

  // API Endpoints (placeholder)
  static const String apiBaseUrl = 'https://api.example.com';

  // Validation
  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 20;
  static const int phoneNumberLength = 10;

  // Date Formats
  static const String dateFormatShort = 'dd/MM/yyyy';
  static const String dateFormatLong = 'dd MMMM yyyy';
  static const String timeFormat = 'HH:mm';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';
}
