import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/app_constants.dart';
import '../data/diet_plan_model.dart';

abstract class DietPlanRepository {
  Future<List<DietPlanModel>> getPublicPlans();
  Future<DietPlanModel?> getPlan(String planId);
  Future<void> createPlan(DietPlanModel plan);
  Future<void> updatePlan(DietPlanModel plan);
  Future<void> deletePlan(String planId);
  Stream<List<AssignedPlanModel>> watchAssignedPlans(String memberId);
  Future<void> assignPlan({
    required String memberId,
    required String planId,
    required String planName,
    required String trainerUid,
  });
}

class FirebaseDietPlanRepository implements DietPlanRepository {
  FirebaseDietPlanRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _plansCol =>
      _db.collection(AppConstants.colDietPlans);

  @override
  Future<List<DietPlanModel>> getPublicPlans() async {
    final snap = await _plansCol
        .where('isPublic', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .get();
    return snap.docs.map((d) => DietPlanModel.fromJson(d.data())).toList();
  }

  @override
  Future<DietPlanModel?> getPlan(String planId) async {
    final doc = await _plansCol.doc(planId).get();
    if (!doc.exists) return null;
    return DietPlanModel.fromJson(doc.data()!);
  }

  @override
  Future<void> createPlan(DietPlanModel plan) async {
    await _plansCol.doc(plan.planId).set(plan.toJson());
  }

  @override
  Future<void> updatePlan(DietPlanModel plan) async {
    await _plansCol.doc(plan.planId).update(plan.toJson());
  }

  @override
  Future<void> deletePlan(String planId) async {
    await _plansCol.doc(planId).delete();
  }

  @override
  Stream<List<AssignedPlanModel>> watchAssignedPlans(String memberId) {
    return _db
        .collection(AppConstants.colUsers)
        .doc(memberId)
        .collection(AppConstants.subColAssignedPlans)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => AssignedPlanModel.fromJson(d.data())).toList());
  }

  @override
  Future<void> assignPlan({
    required String memberId,
    required String planId,
    required String planName,
    required String trainerUid,
  }) async {
    final ref = _db
        .collection(AppConstants.colUsers)
        .doc(memberId)
        .collection(AppConstants.subColAssignedPlans)
        .doc();

    final model = AssignedPlanModel(
      assignmentId: ref.id,
      planId: planId,
      planName: planName,
      assignedBy: trainerUid,
      startDate: DateTime.now(),
      isActive: true,
    );

    await ref.set(model.toJson());
  }
}
