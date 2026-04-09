import 'package:dio/dio.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';

/// Handles all Stripe + Cloud Function communication.
/// The secret key NEVER leaves the server — this class only holds
/// the publishable key and coordinates with Firebase Cloud Functions.
class StripeService {
  StripeService() {
    Stripe.publishableKey = AppConstants.stripePublishableKey;
    Stripe.merchantIdentifier = 'merchant.com.fitcore.app';
  }

  final Dio _dio = Dio(BaseOptions(
    baseUrl: AppConstants.functionsBaseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 15),
  ));

  /// Step 1: Ask the Cloud Function to create a PaymentIntent / Subscription.
  /// Returns the `clientSecret` for the PaymentSheet.
  Future<String> createCheckoutSession({
    required String memberId,
    required String stripePriceId,
    required String idToken, // Firebase ID token for auth
  }) async {
    try {
      final response = await _dio.post(
        '/createStripeCheckout',
        data: {
          'memberId': memberId,
          'priceId': stripePriceId,
        },
        options: Options(headers: {'Authorization': 'Bearer $idToken'}),
      );

      final clientSecret = response.data['clientSecret'] as String?;
      if (clientSecret == null) throw Exception('Missing clientSecret');
      return clientSecret;
    } on DioException catch (e) {
      throw Exception(
          'Payment initialisation failed: ${e.response?.data ?? e.message}');
    }
  }

  /// Step 2: Display the Stripe PaymentSheet and confirm payment.
  Future<bool> presentPaymentSheet({
    required String clientSecret,
    required String customerEmail,
  }) async {
    await Stripe.instance.initPaymentSheet(
      paymentSheetParameters: SetupPaymentSheetParameters(
        paymentIntentClientSecret: clientSecret,
        merchantDisplayName: 'FitCore Gym',
        style: ThemeMode.dark,
        billingDetails: BillingDetails(email: customerEmail),
        allowsDelayedPaymentMethods: true,
      ),
    );

    try {
      await Stripe.instance.presentPaymentSheet();
      return true; // Payment confirmed
    } on StripeException catch (e) {
      if (e.error.code == FailureCode.Canceled) return false;
      throw Exception('Payment failed: ${e.error.localizedMessage}');
    }
  }

  /// Cancel a subscription via Cloud Function.
  Future<void> cancelSubscription({
    required String stripeSubscriptionId,
    required String idToken,
  }) async {
    await _dio.post(
      '/cancelSubscription',
      data: {'subscriptionId': stripeSubscriptionId},
      options: Options(headers: {'Authorization': 'Bearer $idToken'}),
    );
  }
}

final stripeServiceProvider = Provider<StripeService>((ref) => StripeService());
