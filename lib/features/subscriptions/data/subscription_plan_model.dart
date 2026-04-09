import 'package:freezed_annotation/freezed_annotation.dart';

part 'subscription_plan_model.freezed.dart';
part 'subscription_plan_model.g.dart';

@freezed
class SubscriptionPlanModel with _$SubscriptionPlanModel {
  const factory SubscriptionPlanModel({
    required String planId,
    required String name,
    required String description,
    required int price,               // In paise (₹ × 100)
    @Default('inr') String currency,
    required String billingInterval,  // 'monthly' | 'quarterly' | 'annual'
    @Default([]) List<String> features,
    required String stripePriceId,
    @Default(true) bool isActive,
    DateTime? createdAt,
  }) = _SubscriptionPlanModel;

  factory SubscriptionPlanModel.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionPlanModelFromJson(json);
}

extension SubscriptionPlanX on SubscriptionPlanModel {
  double get priceInRupees => price / 100.0;
  String get displayPrice => '₹${priceInRupees.toStringAsFixed(0)}';

  String get intervalLabel {
    switch (billingInterval) {
      case 'monthly':
        return '/ month';
      case 'quarterly':
        return '/ 3 months';
      case 'annual':
        return '/ year';
      default:
        return '';
    }
  }

  /// Best-value badge for annual plans
  bool get isBestValue => billingInterval == 'annual';
}
