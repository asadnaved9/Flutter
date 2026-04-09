import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/gradient_button.dart';
import '../data/subscription_plan_model.dart';
import '../data/subscription_repository.dart';
import '../domain/stripe_service.dart';

final plansProvider = FutureProvider<List<SubscriptionPlanModel>>((ref) {
  return ref.read(subscriptionRepositoryProvider).getPlans();
});

final subscriptionRepositoryProvider =
    Provider((ref) => FirebaseSubscriptionRepository());

class PlansPage extends ConsumerStatefulWidget {
  const PlansPage({super.key});

  @override
  ConsumerState<PlansPage> createState() => _PlansPageState();
}

class _PlansPageState extends ConsumerState<PlansPage> {
  String? _selectedPlanId;
  bool _isProcessing = false;

  Future<void> _subscribe(SubscriptionPlanModel plan) async {
    setState(() => _isProcessing = true);
    try {
      final user = FirebaseAuth.instance.currentUser!;
      final idToken = await user.getIdToken() ?? '';
      final stripe = ref.read(stripeServiceProvider);

      final clientSecret = await stripe.createCheckoutSession(
        memberId: user.uid,
        stripePriceId: plan.stripePriceId,
        idToken: idToken,
      );

      final success = await stripe.presentPaymentSheet(
        clientSecret: clientSecret,
        customerEmail: user.email ?? '',
      );

      if (success && mounted) {
        context.showSnackBar('🎉 Subscription activated! Welcome to FitCore.');
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) context.showSnackBar(e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final plansAsync = ref.watch(plansProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose a Plan'),
        centerTitle: true,
      ),
      body: plansAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            Center(child: Text('Failed to load plans: $e')),
        data: (plans) => Column(
          children: [
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: plans.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (_, i) => _PlanCard(
                  plan: plans[i],
                  isSelected: _selectedPlanId == plans[i].planId,
                  onTap: () =>
                      setState(() => _selectedPlanId = plans[i].planId),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 36),
              child: GradientButton(
                label: _selectedPlanId == null
                    ? 'Select a Plan'
                    : 'Subscribe Now',
                onPressed: _selectedPlanId == null || _isProcessing
                    ? null
                    : () {
                        final plan = plans.firstWhere(
                            (p) => p.planId == _selectedPlanId);
                        _subscribe(plan);
                      },
                isLoading: _isProcessing,
                icon: Icons.payment_rounded,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.isSelected,
    required this.onTap,
  });
  final SubscriptionPlanModel plan;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppConstants.animMedium,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.bgSurface,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.2),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  )
                ]
              : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(plan.name, style: AppTextStyles.headlineMedium),
                        if (plan.isBestValue) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              gradient: AppGradients.accentGradient,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'BEST VALUE',
                              style: AppTextStyles.caption.copyWith(
                                  color: Colors.black,
                                  fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${plan.displayPrice} ${plan.intervalLabel}',
                      style: AppTextStyles.bodyMedium,
                    ),
                  ],
                ),
                if (isSelected)
                  const Icon(Icons.check_circle_rounded,
                      color: AppColors.primary, size: 26),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(color: AppColors.bgSurface),
            const SizedBox(height: 12),
            ...plan.features.map(
              (f) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    const Icon(Icons.check_rounded,
                        color: AppColors.success, size: 16),
                    const SizedBox(width: 10),
                    Text(f, style: AppTextStyles.bodyMedium),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
