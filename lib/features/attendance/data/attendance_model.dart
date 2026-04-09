import 'package:freezed_annotation/freezed_annotation.dart';

part 'attendance_model.freezed.dart';
part 'attendance_model.g.dart';

@freezed
class AttendanceModel with _$AttendanceModel {
  const factory AttendanceModel({
    required String attendanceId,
    required String memberId,
    required DateTime checkInTime,
    DateTime? checkOutTime,
    @Default('qr') String checkInMethod,
    String? gymLocationId,
    String? notes,
  }) = _AttendanceModel;

  factory AttendanceModel.fromJson(Map<String, dynamic> json) =>
      _$AttendanceModelFromJson(json);
}

extension AttendanceModelX on AttendanceModel {
  bool get isCheckedIn => checkOutTime == null;

  Duration? get duration {
    if (checkOutTime == null) return null;
    return checkOutTime!.difference(checkInTime);
  }

  String get durationLabel {
    final d = duration;
    if (d == null) return 'Ongoing';
    final h = d.inHours;
    final m = d.inMinutes % 60;
    if (h > 0) return '${h}h ${m}m';
    return '${m}m';
  }
}
