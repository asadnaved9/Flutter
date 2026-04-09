import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

@freezed
class UserModel with _$UserModel {
  const factory UserModel({
    required String uid,
    required String fullName,
    required String email,
    String? phoneNumber,
    String? avatarUrl,
    @Default('member') String role,
    DateTime? joinDate,
    @Default(true) bool isActive,
    EmergencyContact? emergencyContact,
    String? stripeCustomerId,
    String? fcmToken,
    CurrentSubscriptionSnapshot? currentSubscription,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);
}

@freezed
class EmergencyContact with _$EmergencyContact {
  const factory EmergencyContact({
    required String name,
    required String phone,
  }) = _EmergencyContact;

  factory EmergencyContact.fromJson(Map<String, dynamic> json) =>
      _$EmergencyContactFromJson(json);
}

@freezed
class CurrentSubscriptionSnapshot with _$CurrentSubscriptionSnapshot {
  const factory CurrentSubscriptionSnapshot({
    required String planId,
    required String planName,
    required String status,
    DateTime? startDate,
    DateTime? endDate,
  }) = _CurrentSubscriptionSnapshot;

  factory CurrentSubscriptionSnapshot.fromJson(Map<String, dynamic> json) =>
      _$CurrentSubscriptionSnapshotFromJson(json);

  // Helpers (implemented via extension below)
}

extension SubscriptionSnapshotX on CurrentSubscriptionSnapshot {
  bool get isActive => status == 'active' || status == 'trialing';
  bool get isExpired => status == 'expired' || status == 'canceled';

  int get daysRemaining {
    if (endDate == null) return 0;
    return endDate!.difference(DateTime.now()).inDays.clamp(0, 9999);
  }

  bool get isExpiringSoon => daysRemaining <= 3 && isActive;
}
