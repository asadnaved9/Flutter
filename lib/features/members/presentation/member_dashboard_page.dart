import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/utils/extensions.dart';
import '../../auth/domain/auth_provider.dart';
import '../domain/member_provider.dart';
import '../../subscriptions/presentation/subscription_status_card.dart';
import '../../attendance/presentation/attendance_quick_card.dart';

class MemberDashboardPage extends ConsumerWidget {
  const MemberDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (user) {
          if (user == null) return const SizedBox();
          return CustomScrollView(
            slivers: [
              // ── App Bar ─────────────────────────────────────────────────
              SliverAppBar(
                expandedHeight: 160,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF1A0800), AppColors.bg],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Good ${_greeting()},',
                                      style: AppTextStyles.bodyMedium,
                                    ),
                                    Text(
                                      user.fullName.split(' ').first,
                                      style: AppTextStyles.displayMedium,
                                    ),
                                  ],
                                ),
                                GestureDetector(
                                  onTap: () =>
                                      context.push(AppRoutes.memberProfile),
                                  child: CircleAvatar(
                                    radius: 26,
                                    backgroundColor: AppColors.bgSurface,
                                    backgroundImage: user.avatarUrl != null
                                        ? NetworkImage(user.avatarUrl!)
                                        : null,
                                    child: user.avatarUrl == null
                                        ? Text(
                                            user.fullName[0].toUpperCase(),
                                            style: AppTextStyles.headlineMedium
                                                .copyWith(
                                                    color: AppColors.primary),
                                          )
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // ── Subscription Card ──────────────────────────────────
                    SubscriptionStatusCard(user: user),
                    const SizedBox(height: 24),

                    // ── Quick Actions ──────────────────────────────────────
                    Text('Quick Actions',
                        style: AppTextStyles.headlineMedium),
                    const SizedBox(height: 14),
                    _QuickActionsGrid(),
                    const SizedBox(height: 28),

                    // ── Today's Attendance ─────────────────────────────────
                    AttendanceQuickCard(memberId: user.uid),
                    const SizedBox(height: 28),

                    // ── Motivational Stat Row ──────────────────────────────
                    _StatsRow(uid: user.uid),
                    const SizedBox(height: 40),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: _BottomNav(),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'morning';
    if (hour < 17) return 'afternoon';
    return 'evening';
  }
}

class _QuickActionsGrid extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = [
      _QuickAction(
        icon: Icons.qr_code_scanner_rounded,
        label: 'Check In',
        color: AppColors.primary,
        onTap: () => context.push(AppRoutes.qrScanner),
      ),
      _QuickAction(
        icon: Icons.restaurant_menu_rounded,
        label: 'Diet Plan',
        color: AppColors.accent,
        onTap: () => context.push(AppRoutes.dietPlanList),
      ),
      _QuickAction(
        icon: Icons.card_membership_rounded,
        label: 'Membership',
        color: AppColors.tierGold,
        onTap: () => context.push(AppRoutes.plans),
      ),
      _QuickAction(
        icon: Icons.history_rounded,
        label: 'History',
        color: AppColors.info,
        onTap: () => context.push(AppRoutes.attendanceHistory),
      ),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: actions.map((a) => _QuickActionCard(action: a)).toList(),
    );
  }
}

class _QuickAction {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap});
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({required this.action});
  final _QuickAction action;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: action.onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: action.color.withOpacity(0.18)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: action.color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(action.icon, color: action.color, size: 22),
            ),
            const SizedBox(height: 10),
            Text(action.label, style: AppTextStyles.titleMedium),
          ],
        ),
      ),
    );
  }
}

class _StatsRow extends ConsumerWidget {
  const _StatsRow({required this.uid});
  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            label: 'Check-ins',
            value: '—',
            icon: Icons.check_circle_outline_rounded,
            color: AppColors.success,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            label: 'Days Active',
            value: '—',
            icon: Icons.calendar_month_rounded,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            label: 'Streak',
            value: '🔥 —',
            icon: Icons.local_fire_department_rounded,
            color: AppColors.warning,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(value, style: AppTextStyles.titleMedium),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}

class _BottomNav extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgCard,
        border: Border(top: BorderSide(color: AppColors.bgSurface)),
      ),
      child: BottomNavigationBar(
        currentIndex: 0,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.qr_code_rounded), label: 'Scan'),
          BottomNavigationBarItem(
              icon: Icon(Icons.restaurant_rounded), label: 'Diet'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
        onTap: (idx) {
          switch (idx) {
            case 1:
              context.push(AppRoutes.qrScanner);
              break;
            case 2:
              context.push(AppRoutes.dietPlanList);
              break;
            case 3:
              context.push(AppRoutes.memberProfile);
              break;
          }
        },
      ),
    );
  }
}
