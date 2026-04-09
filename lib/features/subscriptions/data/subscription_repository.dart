import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/app_constants.dart';
import '../data/subscription_plan_model.dart';
import '../data/subscription_model.dart';

abstract class SubscriptionRepository {
  Future<List<SubscriptionPlanModel>> getPlans();
  Stream<SubscriptionModel?> watchActiveSubscription(String memberId);
  Future<List<SubscriptionModel>> getMemberHistory(String memberId);
  Future<String> createCheckoutSession({
    required String memberId,
    required String stripePriceId,
  });
}

class FirebaseSubscriptionRepository implements SubscriptionRepository {
  FirebaseSubscriptionRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  @override
  Future<List<SubscriptionPlanModel>> getPlans() async {
    final snap = await _db
        .collection(AppConstants.colSubscriptionPlans)
        .where('isActive', isEqualTo: true)
        .orderBy('price')
        .get();

    return snap.docs
        .map((d) => SubscriptionPlanModel.fromJson(d.data()))
        .toList();
  }

  @override
  Stream<SubscriptionModel?> watchActiveSubscription(String memberId) {
    return _db
        .collection(AppConstants.colSubscriptions)
        .where('memberId', isEqualTo: memberId)
        .where('status', whereIn: ['active', 'trialing'])
        .orderBy('startDate', descending: true)
        .limit(1)
        .snapshots()
        .map((snap) {
          if (snap.docs.isEmpty) return null;
          return SubscriptionModel.fromJson(snap.docs.first.data());
        });
  }

  @override
  Future<List<SubscriptionModel>> getMemberHistory(String memberId) async {
    final snap = await _db
        .collection(AppConstants.colSubscriptions)
        .where('memberId', isEqualTo: memberId)
        .orderBy('startDate', descending: true)
        .get();

    return snap.docs
        .map((d) => SubscriptionModel.fromJson(d.data()))
        .toList();
  }

  /// Calls the Cloud Function to create a Stripe checkout session.
  /// Returns the Stripe clientSecret for the PaymentSheet.
  @override
  Future<String> createCheckoutSession({
    required String memberId,
    required String stripePriceId,
  }) async {
    // This is handled by the Flutter presentation layer via dio + Cloud Function.
    // Returning a placeholder — implementation lives in SubscriptionService.
    throw UnimplementedError(
        'Use SubscriptionService.createCheckoutSession() instead.');
  }
}
