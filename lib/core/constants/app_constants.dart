class AppConstants {
  AppConstants._();

  // App info
  static const appName = 'FitCore';
  static const appVersion = '1.0.0';

  // Firestore collections
  static const colUsers = 'users';
  static const colSubscriptionPlans = 'subscription_plans';
  static const colSubscriptions = 'subscriptions';
  static const colDietPlans = 'diet_plans';
  static const colGymLocations = 'gym_locations';

  // Firestore sub-collections
  static const subColAttendance = 'attendance';
  static const subColAssignedPlans = 'assigned_plans';

  // User roles
  static const roleMember = 'member';
  static const roleAdmin = 'admin';
  static const roleTrainer = 'trainer';

  // Subscription statuses
  static const subStatusActive = 'active';
  static const subStatusExpired = 'expired';
  static const subStatusCanceled = 'canceled';
  static const subStatusTrialing = 'trialing';
  static const subStatusPastDue = 'past_due';

  // Check-in methods
  static const checkInQr = 'qr';
  static const checkInManual = 'manual';

  // Shared pref keys
  static const prefOnboarded = 'onboarded';
  static const prefThemeMode = 'theme_mode';

  // Stripe publishable key (REPLACE with your actual key)
  static const stripePublishableKey =
      'pk_test_REPLACE_WITH_YOUR_STRIPE_PUBLISHABLE_KEY';

  // Cloud Functions base URL (set after Firebase deploy)
  static const functionsBaseUrl =
      'https://us-central1-YOUR_PROJECT_ID.cloudfunctions.net';

  // Pagination
  static const pageSize = 20;

  // Animation durations
  static const animFast = Duration(milliseconds: 150);
  static const animMedium = Duration(milliseconds: 300);
  static const animSlow = Duration(milliseconds: 500);
}
