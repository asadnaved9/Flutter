import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/extensions.dart';
import '../data/attendance_repository.dart';

class AttendanceQuickCard extends ConsumerWidget {
  const AttendanceQuickCard({super.key, required this.memberId});
  final String memberId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.bgSurface),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.access_time_rounded,
                  color: AppColors.accent, size: 20),
              const SizedBox(width: 8),
              Text("Today's Session", style: AppTextStyles.headlineMedium),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _SessionDot(isActive: true),
              const SizedBox(width: 10),
              Text(
                'Checked in at ${DateTime.now().formattedDateTime}',
                style: AppTextStyles.bodyMedium,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SessionDot extends StatelessWidget {
  const _SessionDot({required this.isActive});
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: isActive ? AppColors.success : AppColors.textMuted,
        shape: BoxShape.circle,
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: AppColors.success.withOpacity(0.5),
                  blurRadius: 6,
                )
              ]
            : [],
      ),
    );
  }
}
