import 'package:freezed_annotation/freezed_annotation.dart';

part 'diet_plan_model.freezed.dart';
part 'diet_plan_model.g.dart';

@freezed
class DietPlanModel with _$DietPlanModel {
  const factory DietPlanModel({
    required String planId,
    required String planName,
    required String createdBy,
    required String targetGoal,   // 'weight_loss' | 'muscle_gain' | 'maintenance' | 'endurance'
    required int dailyCalories,
    required MacroBreakdown macros,
    required int durationDays,
    @Default([]) List<MealEntry> meals,
    @Default(false) bool isPublic,
    DateTime? createdAt,
  }) = _DietPlanModel;

  factory DietPlanModel.fromJson(Map<String, dynamic> json) =>
      _$DietPlanModelFromJson(json);
}

@freezed
class MacroBreakdown with _$MacroBreakdown {
  const factory MacroBreakdown({
    required int proteinG,
    required int carbsG,
    required int fatG,
  }) = _MacroBreakdown;

  factory MacroBreakdown.fromJson(Map<String, dynamic> json) =>
      _$MacroBreakdownFromJson(json);
}

extension MacroBreakdownX on MacroBreakdown {
  int get totalCalories => (proteinG * 4) + (carbsG * 4) + (fatG * 9);

  double get proteinPct => proteinG * 4 / totalCalories * 100;
  double get carbsPct => carbsG * 4 / totalCalories * 100;
  double get fatPct => fatG * 9 / totalCalories * 100;
}

@freezed
class MealEntry with _$MealEntry {
  const factory MealEntry({
    required String mealName,
    required String time,          // "08:00"
    @Default([]) List<FoodItem> foods,
  }) = _MealEntry;

  factory MealEntry.fromJson(Map<String, dynamic> json) =>
      _$MealEntryFromJson(json);
}

@freezed
class FoodItem with _$FoodItem {
  const factory FoodItem({
    required String foodName,
    required String quantity,
    required int calories,
    required MacroBreakdown macros,
  }) = _FoodItem;

  factory FoodItem.fromJson(Map<String, dynamic> json) =>
      _$FoodItemFromJson(json);
}

// ── Assigned Plan Model ───────────────────────────────────────────────────────

@freezed
class AssignedPlanModel with _$AssignedPlanModel {
  const factory AssignedPlanModel({
    required String assignmentId,
    required String planId,
    required String planName,
    required String assignedBy,
    DateTime? startDate,
    DateTime? endDate,
    @Default(true) bool isActive,
    PlanProgress? progress,
  }) = _AssignedPlanModel;

  factory AssignedPlanModel.fromJson(Map<String, dynamic> json) =>
      _$AssignedPlanModelFromJson(json);
}

@freezed
class PlanProgress with _$PlanProgress {
  const factory PlanProgress({
    @Default([]) List<WeightEntry> weeklyWeightLog,
    @Default(0) int adherenceScore,
  }) = _PlanProgress;

  factory PlanProgress.fromJson(Map<String, dynamic> json) =>
      _$PlanProgressFromJson(json);
}

@freezed
class WeightEntry with _$WeightEntry {
  const factory WeightEntry({
    required DateTime date,
    required double weightKg,
  }) = _WeightEntry;

  factory WeightEntry.fromJson(Map<String, dynamic> json) =>
      _$WeightEntryFromJson(json);
}
