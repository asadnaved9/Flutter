import 'package:freezed_annotation/freezed_annotation.dart';

part 'subscription_model.freezed.dart';
part 'subscription_model.g.dart';

@freezed
class SubscriptionModel with _$SubscriptionModel {
  const factory SubscriptionModel({
    required String subscriptionId,
    required String memberId,
    required String planId,
    String? stripeSubscriptionId,
    required String status,
    DateTime? startDate,
    DateTime? endDate,
    @Default(true) bool autoRenew,
    @Default(0) int amountPaid,
    @Default('inr') String currency,
    PaymentMethodSnapshot? paymentMethod,
    @Default([]) List<InvoiceSummary> invoices,
  }) = _SubscriptionModel;

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionModelFromJson(json);
}

@freezed
class PaymentMethodSnapshot with _$PaymentMethodSnapshot {
  const factory PaymentMethodSnapshot({
    required String brand,
    required String last4,
  }) = _PaymentMethodSnapshot;

  factory PaymentMethodSnapshot.fromJson(Map<String, dynamic> json) =>
      _$PaymentMethodSnapshotFromJson(json);
}

@freezed
class InvoiceSummary with _$InvoiceSummary {
  const factory InvoiceSummary({
    required String invoiceId,
    required int amount,
    DateTime? paidAt,
    String? pdfUrl,
  }) = _InvoiceSummary;

  factory InvoiceSummary.fromJson(Map<String, dynamic> json) =>
      _$InvoiceSummaryFromJson(json);
}
