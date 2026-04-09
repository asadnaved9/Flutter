import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/app_constants.dart';
import '../data/user_model.dart';

// ── Failure ───────────────────────────────────────────────────────────────────
class MemberFailure implements Exception {
  final String message;
  const MemberFailure(this.message);
}

// ── Repository Interface ──────────────────────────────────────────────────────
abstract class MemberRepository {
  Stream<UserModel?> watchMember(String uid);
  Future<UserModel?> getMember(String uid);
  Future<List<UserModel>> getMembers({
    DocumentSnapshot? startAfter,
    int limit = AppConstants.pageSize,
  });
  Future<void> updateMember(UserModel user);
  Future<void> updateFcmToken(String uid, String token);
  Future<int> getActiveMemberCount();
}

// ── Implementation ────────────────────────────────────────────────────────────
class FirebaseMemberRepository implements MemberRepository {
  FirebaseMemberRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(AppConstants.colUsers);

  @override
  Stream<UserModel?> watchMember(String uid) {
    return _col.doc(uid).snapshots().map((snap) {
      if (!snap.exists || snap.data() == null) return null;
      return UserModel.fromJson(snap.data()!);
    });
  }

  @override
  Future<UserModel?> getMember(String uid) async {
    final doc = await _col.doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromJson(doc.data()!);
  }

  @override
  Future<List<UserModel>> getMembers({
    DocumentSnapshot? startAfter,
    int limit = AppConstants.pageSize,
  }) async {
    Query<Map<String, dynamic>> query = _col
        .where('role', isEqualTo: AppConstants.roleMember)
        .orderBy('joinDate', descending: true)
        .limit(limit);

    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }

    final snap = await query.get();
    return snap.docs.map((d) => UserModel.fromJson(d.data())).toList();
  }

  @override
  Future<void> updateMember(UserModel user) async {
    await _col.doc(user.uid).update(user.toJson());
  }

  @override
  Future<void> updateFcmToken(String uid, String token) async {
    await _col.doc(uid).update({'fcmToken': token});
  }

  @override
  Future<int> getActiveMemberCount() async {
    final snap = await _col
        .where('isActive', isEqualTo: true)
        .where('role', isEqualTo: AppConstants.roleMember)
        .count()
        .get();
    return snap.count ?? 0;
  }
}
