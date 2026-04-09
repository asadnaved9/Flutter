import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/domain/auth_provider.dart';
import '../../core/constants/app_routes.dart';
import '../../core/constants/app_constants.dart';

// Pages
import '../../features/auth/presentation/login_page.dart';
import '../../features/auth/presentation/register_page.dart';
import '../../features/auth/presentation/forgot_password_page.dart';
import '../../features/members/presentation/member_dashboard_page.dart';
import '../../features/members/presentation/member_profile_page.dart';
import '../../features/subscriptions/presentation/plans_page.dart';
import '../../features/subscriptions/presentation/subscription_history_page.dart';
import '../../features/attendance/presentation/qr_scanner_page.dart';
import '../../features/attendance/presentation/attendance_history_page.dart';
import '../../features/diet_plans/presentation/diet_plan_list_page.dart';
import '../../features/diet_plans/presentation/diet_plan_detail_page.dart';
import '../../features/admin/presentation/admin_dashboard_page.dart';
import '../../features/admin/presentation/admin_pages_stub.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.login,
    debugLogDiagnostics: true,
    redirect: (context, state) async {
      final authState = ref.read(authStateProvider);
      final isLoggedIn = authState.when(
        data: (u) => u != null,
        loading: () => false,
        error: (_, __) => false,
      );

      final isOnAuth = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register ||
          state.matchedLocation == AppRoutes.forgotPassword;

      if (!isLoggedIn && !isOnAuth) return AppRoutes.login;

      if (isLoggedIn && isOnAuth) {
        // Determine where to route based on role
        final user = ref.read(currentUserProvider).value;
        if (user?.role == AppConstants.roleAdmin ||
            user?.role == AppConstants.roleTrainer) {
          return AppRoutes.adminDashboard;
        }
        return AppRoutes.memberDashboard;
      }

      return null;
    },
    routes: [
      // ── Auth ──────────────────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (_, __) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        builder: (_, __) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        name: 'forgotPassword',
        builder: (_, __) => const ForgotPasswordPage(),
      ),

      // ── Member Shell ───────────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.memberDashboard,
        name: 'memberDashboard',
        builder: (_, __) => const MemberDashboardPage(),
        routes: [
          GoRoute(
            path: 'profile',
            name: 'memberProfile',
            builder: (_, __) => const MemberProfilePage(),
          ),
          GoRoute(
            path: 'plans',
            name: 'plans',
            builder: (_, __) => const PlansPage(),
          ),
          GoRoute(
            path: 'subscription/history',
            name: 'subscriptionHistory',
            builder: (_, __) => const SubscriptionHistoryPage(),
          ),
          GoRoute(
            path: 'attendance/scan',
            name: 'qrScanner',
            builder: (_, __) => const QrScannerPage(),
          ),
          GoRoute(
            path: 'attendance/history',
            name: 'attendanceHistory',
            builder: (_, __) => const AttendanceHistoryPage(),
          ),
          GoRoute(
            path: 'diet-plans',
            name: 'dietPlanList',
            builder: (_, __) => const DietPlanListPage(),
            routes: [
              GoRoute(
                path: ':planId',
                name: 'dietPlanDetail',
                builder: (ctx, state) => DietPlanDetailPage(
                  planId: state.pathParameters['planId']!,
                ),
              ),
            ],
          ),
        ],
      ),

      // ── Admin Shell ────────────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.adminDashboard,
        name: 'adminDashboard',
        builder: (_, __) => const AdminDashboardPage(),
        routes: [
          GoRoute(
            path: 'members',
            name: 'adminMembers',
            builder: (_, __) => const AdminMembersPage(),
          ),
          GoRoute(
            path: 'diet-plans',
            name: 'adminDietPlans',
            builder: (_, __) => const AdminDietPlansPage(),
          ),
          GoRoute(
            path: 'revenue',
            name: 'adminRevenue',
            builder: (_, __) => const AdminRevenuePage(),
          ),
          GoRoute(
            path: 'attendance/live',
            name: 'adminLiveAttendance',
            builder: (_, __) => const AdminLiveAttendancePage(),
          ),
        ],
      ),
    ],
  );
});
