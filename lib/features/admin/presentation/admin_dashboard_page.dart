import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/extensions.dart';
import '../../members/domain/member_provider.dart';
import '../../attendance/data/attendance_repository.dart';

class AdminDashboardPage extends ConsumerWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memberCount = ref.watch(activeMemberCountProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: AppGradients.primaryGradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.fitness_center_rounded,
                  color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            const Text('Admin Dashboard'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── KPI Cards ──────────────────────────────────────────────────
            Text('Overview', style: AppTextStyles.headlineLarge),
            const SizedBox(height: 14),
            _KpiRow(memberCount: memberCount),
            const SizedBox(height: 28),

            // ── Revenue Chart ──────────────────────────────────────────────
            Text('Monthly Revenue', style: AppTextStyles.headlineLarge),
            const SizedBox(height: 14),
            _RevenueChart(),
            const SizedBox(height: 28),

            // ── Live Check-ins ─────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Live Check-ins', style: AppTextStyles.headlineLarge),
                TextButton(
                  onPressed: () {},
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _LiveCheckInsCard(),
            const SizedBox(height: 28),

            // ── Admin Nav Tiles ────────────────────────────────────────────
            Text('Management', style: AppTextStyles.headlineLarge),
            const SizedBox(height: 14),
            _AdminNavGrid(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

// ── KPI Row ──────────────────────────────────────────────────────────────────

class _KpiRow extends StatelessWidget {
  const _KpiRow({required this.memberCount});
  final AsyncValue<int> memberCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _KpiCard(
            title: 'Active Members',
            value: memberCount.when(
              data: (n) => '$n',
              loading: () => '…',
              error: (_, __) => '—',
            ),
            icon: Icons.people_rounded,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _KpiCard(
            title: 'Today\'s Check-ins',
            value: '—',
            icon: Icons.login_rounded,
            color: AppColors.accent,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _KpiCard(
            title: 'Revenue',
            value: '₹—',
            icon: Icons.currency_rupee_rounded,
            color: AppColors.tierGold,
          ),
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard(
      {required this.title,
      required this.value,
      required this.icon,
      required this.color});
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 10),
          Text(value,
              style: AppTextStyles.headlineLarge.copyWith(color: color)),
          const SizedBox(height: 4),
          Text(title, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}

// ── Revenue Bar Chart ─────────────────────────────────────────────────────────

class _RevenueChart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final data = [
      (month: 'Oct', value: 42000.0),
      (month: 'Nov', value: 55000.0),
      (month: 'Dec', value: 38000.0),
      (month: 'Jan', value: 63000.0),
      (month: 'Feb', value: 71000.0),
      (month: 'Mar', value: 58000.0),
    ];

    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(20),
      ),
      child: BarChart(
        BarChartData(
          barTouchData: BarTouchData(enabled: true),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (val, _) {
                  final idx = val.toInt();
                  if (idx < 0 || idx >= data.length) {
                    return const SizedBox();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child:
                        Text(data[idx].month, style: AppTextStyles.caption),
                  );
                },
                reservedSize: 24,
              ),
            ),
            leftTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(
            show: true,
            getDrawingHorizontalLine: (_) => FlLine(
              color: AppColors.bgSurface,
              strokeWidth: 1,
            ),
            drawVerticalLine: false,
          ),
          borderData: FlBorderData(show: false),
          barGroups: data.asMap().entries.map((e) {
            return BarChartGroupData(
              x: e.key,
              barRods: [
                BarChartRodData(
                  toY: e.value,
                  gradient: AppGradients.primaryGradient,
                  width: 28,
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(6)),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}

// ── Live Check-ins ────────────────────────────────────────────────────────────

class _LiveCheckInsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: AppColors.success,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.success.withOpacity(0.5),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text('— members currently in the gym',
              style: AppTextStyles.bodyLarge),
        ],
      ),
    );
  }
}

// ── Admin Nav Grid ────────────────────────────────────────────────────────────

class _AdminNavGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final tiles = [
      _NavTile(
          icon: Icons.people_rounded,
          label: 'Members',
          color: AppColors.primary,
          onTap: () {}),
      _NavTile(
          icon: Icons.restaurant_menu_rounded,
          label: 'Diet Plans',
          color: AppColors.accent,
          onTap: () {}),
      _NavTile(
          icon: Icons.bar_chart_rounded,
          label: 'Revenue',
          color: AppColors.tierGold,
          onTap: () {}),
      _NavTile(
          icon: Icons.login_rounded,
          label: 'Live Attendance',
          color: AppColors.success,
          onTap: () {}),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.4,
      children: tiles.map((t) => _NavTileCard(tile: t)).toList(),
    );
  }
}

class _NavTile {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _NavTile(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap});
}

class _NavTileCard extends StatelessWidget {
  const _NavTileCard({required this.tile});
  final _NavTile tile;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: tile.onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: tile.color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: tile.color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(tile.icon, color: tile.color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(tile.label, style: AppTextStyles.titleMedium),
          ],
        ),
      ),
    );
  }
}
