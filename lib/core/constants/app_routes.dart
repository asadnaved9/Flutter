abstract class AppRoutes {
  AppRoutes._();

  // Auth
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';

  // Member
  static const memberDashboard = '/dashboard';
  static const memberProfile = '/profile';
  static const editProfile = '/profile/edit';

  // Subscriptions
  static const plans = '/plans';
  static const checkout = '/checkout';
  static const subscriptionSuccess = '/subscription/success';
  static const subscriptionHistory = '/subscription/history';

  // Attendance
  static const qrScanner = '/attendance/scan';
  static const checkInConfirm = '/attendance/confirm';
  static const attendanceHistory = '/attendance/history';

  // Diet Plans
  static const dietPlanList = '/diet-plans';
  static const dietPlanDetail = '/diet-plans/:planId';
  static const assignedPlan = '/diet-plans/assigned';

  // Admin
  static const adminDashboard = '/admin';
  static const adminMembers = '/admin/members';
  static const adminMemberDetail = '/admin/members/:uid';
  static const adminDietPlans = '/admin/diet-plans';
  static const adminCreateDietPlan = '/admin/diet-plans/create';
  static const adminRevenue = '/admin/revenue';
  static const adminAttendanceLive = '/admin/attendance/live';
}
