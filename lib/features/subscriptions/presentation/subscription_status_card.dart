import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/utils/extensions.dart';
import '../../members/data/user_model.dart';

class SubscriptionStatusCard extends StatelessWidget {
  const SubscriptionStatusCard({super.key, required this.user});
  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final sub = user.currentSubscription;
    final hasActive = sub != null && sub.isActive;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: hasActive
            ? AppGradients.primaryGradient
            : const LinearGradient(
                colors: [AppColors.bgCard, AppColors.bgCardElevated]),
        borderRadius: BorderRadius.circular(20),
        boxShadow: hasActive
            ? [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ]
            : [],
      ),
      child: hasActive
          ? _ActiveSubscription(sub: sub!)
          : _NoSubscription(onTap: () => context.push(AppRoutes.plans)),
    );
  }
}

class _ActiveSubscription extends StatelessWidget {
  const _ActiveSubscription({required this.sub});
  final CurrentSubscriptionSnapshot sub;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sub.planName,
                  style: AppTextStyles.headlineMedium
                      .copyWith(color: Colors.white),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.greenAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Active',
                      style: AppTextStyles.labelMedium
                          .copyWith(color: Colors.white70),
                    ),
                  ],
                ),
              ],
            ),
            const Icon(Icons.card_membership_rounded,
                color: Colors.white, size: 36),
          ],
        ),
        const SizedBox(height: 20),
        if (sub.endDate != null) ...[
          _ProgressIndicator(sub: sub),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Expires ${sub.endDate!.formattedDate}',
                style:
                    AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
              ),
              Text(
                '${sub.daysRemaining} days left',
                style: AppTextStyles.titleMedium
                    .copyWith(color: Colors.white),
              ),
            ],
          ),
          if (sub.isExpiringSoon)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.warning_amber_rounded,
                        color: Colors.white, size: 16),
                    const SizedBox(width: 6),
                    Text('Renew soon!',
                        style: AppTextStyles.labelMedium
                            .copyWith(color: Colors.white)),
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _ProgressIndicator extends StatelessWidget {
  const _ProgressIndicator({required this.sub});
  final CurrentSubscriptionSnapshot sub;

  @override
  Widget build(BuildContext context) {
    if (sub.startDate == null || sub.endDate == null) {
      return const SizedBox();
    }
    final total = sub.endDate!.difference(sub.startDate!).inDays;
    final remaining = sub.daysRemaining;
    final progress = total > 0 ? (total - remaining) / total : 0.0;

    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LinearProgressIndicator(
        value: progress.clamp(0.0, 1.0),
        backgroundColor: Colors.white.withOpacity(0.25),
        valueColor:
            const AlwaysStoppedAnimation<Color>(Colors.white),
        minHeight: 6,
      ),
    );
  }
}

class _NoSubscription extends StatelessWidget {
  const _NoSubscription({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('No Active Plan', style: AppTextStyles.headlineMedium),
              const SizedBox(height: 6),
              Text(
                'Subscribe to unlock full gym access.',
                style: AppTextStyles.bodyMedium,
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: onTap,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    gradient: AppGradients.primaryGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'View Plans',
                    style: AppTextStyles.labelMedium
                        .copyWith(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
        const Icon(Icons.lock_outline_rounded,
            color: AppColors.textMuted, size: 48),
      ],
    );
  }
}
