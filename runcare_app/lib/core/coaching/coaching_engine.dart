import 'dart:math' as math;

import 'package:runcare_app/core/biometrics/biometrics_calculator.dart';
import 'package:runcare_app/core/location/kalman_filter.dart';
import 'package:runcare_app/core/storage/local_store.dart';

class CoachingReport {
  final double weeklyDistanceKm;
  final double weeklyGoalKm;
  final int weeklyRunCount;
  final String avgPaceFormatted;
  final int easyPercent; // Zone 1-2 %
  final int hardPercent; // Zone 3-5 %
  final double acwr; // Acute:Chronic Workload Ratio
  final bool isOverloadRisk;
  final String todayWorkoutTitleVi;
  final String todayWorkoutTitleEn;
  final String todayWorkoutDescVi;
  final String todayWorkoutDescEn;
  final int todayTargetZone;
  final int todayDurationMin;
  final String todayHrRange;
  final String todayCadenceRange;
  final String shoeName;
  final double shoeUsedKm;
  final double shoeMaxKm;
  final bool shoeNeedsReplacement;

  const CoachingReport({
    required this.weeklyDistanceKm,
    required this.weeklyGoalKm,
    required this.weeklyRunCount,
    required this.avgPaceFormatted,
    required this.easyPercent,
    required this.hardPercent,
    required this.acwr,
    required this.isOverloadRisk,
    required this.todayWorkoutTitleVi,
    required this.todayWorkoutTitleEn,
    required this.todayWorkoutDescVi,
    required this.todayWorkoutDescEn,
    required this.todayTargetZone,
    required this.todayDurationMin,
    required this.todayHrRange,
    required this.todayCadenceRange,
    required this.shoeName,
    required this.shoeUsedKm,
    required this.shoeMaxKm,
    required this.shoeNeedsReplacement,
  });
}

/// Evidence-based running analytics & coaching engine:
/// - 80/20 Polarized Intensity Distribution (Zone 1-2 Easy vs Zone 3-5 Hard)
/// - Acute:Chronic Workload Ratio (ACWR: 7-day acute vs 28-day weekly avg)
/// - Karvonen HR-zone targeted workout prescription
/// - Running shoe mileage & replacement health alert (>= 500 km)
class CoachingEngine {
  static const double _acwrOverloadThreshold = 1.3;
  static const int _hardPercentOverloadThreshold = 30;
  static const double _shoeReplacementThresholdKm = 500.0;

  static CoachingReport analyze({
    required List<RunSession> runs,
    required RunnerProfile profile,
    double weeklyGoalKm = 35.0,
    double baseShoeKm = 310.0,
    double shoeMaxKm = 600.0,
    String shoeName = 'Nike Pegasus 41',
    DateTime? now,
  }) {
    final referenceNow = now ?? DateTime.now();
    final sevenDaysAgo = referenceNow.subtract(const Duration(days: 7));
    final twentyEightDaysAgo = referenceNow.subtract(const Duration(days: 28));

    final biometrics = BiometricsCalculator.evaluate(
      weightKg: profile.weightKg,
      heightCm: profile.heightCm,
      age: profile.age,
      sex: profile.sex,
      hrRest: profile.hrRest,
    );

    final zone1 = biometrics.zones[0];
    final zone2 = biometrics.zones[1];
    final zone3 = biometrics.zones[2];
    final zone4 = biometrics.zones[3];

    // Filter runs in 7-day acute and 28-day chronic windows.
    final recent7dRuns = runs
        .where((r) => !r.startedAt.isBefore(sevenDaysAgo))
        .toList();
    final recent28dRuns = runs
        .where((r) => !r.startedAt.isBefore(twentyEightDaysAgo))
        .toList();

    final weeklyRunCount = recent7dRuns.length;
    final weeklyDistanceMeters = recent7dRuns.fold<double>(
      0.0,
      (sum, r) => sum + r.distanceMeters,
    );
    final weeklyDurationSeconds = recent7dRuns.fold<int>(
      0,
      (sum, r) => sum + r.durationSeconds,
    );

    final weeklyDistanceKm = double.parse(
      (weeklyDistanceMeters / 1000.0).toStringAsFixed(2),
    );
    final avgPaceFormatted = RunMath.formatPace(
      weeklyDistanceMeters,
      weeklyDurationSeconds,
    );

    // 80/20 Intensity Distribution (Zone 1-2 Easy vs Zone 3-5 Hard).
    int easySeconds = 0;
    int hardSeconds = 0;
    final zoneSourceRuns = recent7dRuns.isNotEmpty ? recent7dRuns : runs;
    for (final run in zoneSourceRuns) {
      easySeconds += (run.hrZoneSeconds[1] ?? 0) + (run.hrZoneSeconds[2] ?? 0);
      hardSeconds +=
          (run.hrZoneSeconds[3] ?? 0) +
          (run.hrZoneSeconds[4] ?? 0) +
          (run.hrZoneSeconds[5] ?? 0);
    }

    final totalZoneSeconds = easySeconds + hardSeconds;
    final int easyPercent;
    final int hardPercent;
    if (totalZoneSeconds > 0) {
      easyPercent = ((easySeconds / totalZoneSeconds) * 100).round().clamp(
        0,
        100,
      );
      hardPercent = 100 - easyPercent;
    } else {
      easyPercent = 80;
      hardPercent = 20;
    }

    // ACWR: 7-day acute km vs 28-day weekly average chronic km.
    final acuteKm = weeklyDistanceMeters / 1000.0;
    final chronic28dKm = recent28dRuns.fold<double>(
      0.0,
      (sum, r) => sum + (r.distanceMeters / 1000.0),
    );
    final prior21dKm = chronic28dKm - acuteKm;

    final double acwr;
    if (acuteKm <= 0.0) {
      acwr = 0.0;
    } else if (prior21dKm > 0.0) {
      final chronicWeeklyAvgKm = chronic28dKm / 4.0;
      acwr = double.parse((acuteKm / chronicWeeklyAvgKm).toStringAsFixed(2));
    } else {
      // Sparse history fallback: avoid false overload for a runner's first
      // moderate week while still flagging an extreme week-1 volume spike.
      final baselineWeeklyKm = math.max(weeklyGoalKm * 0.5, 10.0);
      acwr = double.parse((acuteKm / baselineWeeklyKm).toStringAsFixed(2));
    }

    final isOverloadRisk =
        acwr > _acwrOverloadThreshold ||
        hardPercent > _hardPercentOverloadThreshold;

    // Next-Workout Recommendation.
    final String todayWorkoutTitleVi;
    final String todayWorkoutTitleEn;
    final String todayWorkoutDescVi;
    final String todayWorkoutDescEn;
    final int todayTargetZone;
    final int todayDurationMin;
    final String todayHrRange;
    final String todayCadenceRange;

    if (isOverloadRisk) {
      todayWorkoutTitleVi = 'Chạy hồi phục nhẹ (Recovery Run)';
      todayWorkoutTitleEn = 'Recovery Run';
      todayWorkoutDescVi =
          'Tải tập đang cao (ACWR ${acwr.toStringAsFixed(2)}, cường độ nặng $hardPercent%). '
          'Chạy chậm thả lỏng 25 phút trong Vùng 1–2 để giảm rủi ro chấn thương và phục hồi tim mạch.';
      todayWorkoutDescEn =
          'Workload is elevated (ACWR ${acwr.toStringAsFixed(2)}, hard intensity $hardPercent%). '
          'Keep it very easy for 25 min in Zone 1–2 to lower injury risk and restore aerobic recovery.';
      todayTargetZone = 1;
      todayDurationMin = 25;
      todayHrRange = '${zone1.minBpm}-${zone2.maxBpm} bpm';
      todayCadenceRange = '165-172 spm';
    } else if (easyPercent >= 78 && weeklyRunCount >= 2) {
      todayWorkoutTitleVi = 'Chạy Tempo / Ngưỡng (Threshold)';
      todayWorkoutTitleEn = 'Tempo / Threshold Run';
      todayWorkoutDescVi =
          'Tỷ lệ 80/20 của bạn rất tốt ($easyPercent% nhẹ). '
          'Hôm nay là thời điểm lý tưởng để chạy 30 phút ở Vùng 3–4 nhằm nâng ngưỡng lactate và tốc độ bền.';
      todayWorkoutDescEn =
          'Your 80/20 balance is on point ($easyPercent% easy). '
          'You are ready for a 30 min quality session in Zone 3–4 to build lactate threshold and sustained speed.';
      todayTargetZone = 3;
      todayDurationMin = 30;
      todayHrRange = '${zone3.minBpm}-${zone4.maxBpm} bpm';
      todayCadenceRange = '176-184 spm';
    } else {
      todayWorkoutTitleVi = 'Chạy nền tảng hiếu khí (Easy Zone 2)';
      todayWorkoutTitleEn = 'Easy Aerobic Base Run';
      if (runs.isEmpty) {
        todayWorkoutDescVi =
            'Bắt đầu hành trình chạy bộ khoa học! Chạy nhẹ nhàng 30 phút trong Vùng 2 theo nguyên tắc 80/20, '
            'duy trì nhịp thở thoải mái có thể trò chuyện.';
        todayWorkoutDescEn =
            'Great day to kick off your running routine! Run comfortably for 30 min in Zone 2 following the 80/20 rule '
            'at a conversational pace to build your aerobic base.';
      } else {
        todayWorkoutDescVi =
            'Xây dựng nền tảng hiếu khí theo nguyên tắc 80/20: chạy đều 30 phút trong Vùng 2, '
            'giữ nhịp tim ổn định và sải chân nhẹ nhàng.';
        todayWorkoutDescEn =
            'Build your aerobic engine with the 80/20 rule: run 30 min steadily in Zone 2, '
            'keeping heart rate controlled and cadence light.';
      }
      todayTargetZone = 2;
      todayDurationMin = 30;
      todayHrRange = '${zone2.minBpm}-${zone2.maxBpm} bpm';
      todayCadenceRange = '170-178 spm';
    }

    // Shoe mileage health tracker.
    final totalRunKm = runs.fold<double>(
      0.0,
      (sum, r) => sum + (r.distanceMeters / 1000.0),
    );
    final shoeUsedKm = double.parse(
      (baseShoeKm + totalRunKm).toStringAsFixed(1),
    );
    final shoeNeedsReplacement = shoeUsedKm >= _shoeReplacementThresholdKm;

    return CoachingReport(
      weeklyDistanceKm: weeklyDistanceKm,
      weeklyGoalKm: weeklyGoalKm,
      weeklyRunCount: weeklyRunCount,
      avgPaceFormatted: avgPaceFormatted,
      easyPercent: easyPercent,
      hardPercent: hardPercent,
      acwr: acwr,
      isOverloadRisk: isOverloadRisk,
      todayWorkoutTitleVi: todayWorkoutTitleVi,
      todayWorkoutTitleEn: todayWorkoutTitleEn,
      todayWorkoutDescVi: todayWorkoutDescVi,
      todayWorkoutDescEn: todayWorkoutDescEn,
      todayTargetZone: todayTargetZone,
      todayDurationMin: todayDurationMin,
      todayHrRange: todayHrRange,
      todayCadenceRange: todayCadenceRange,
      shoeName: shoeName,
      shoeUsedKm: shoeUsedKm,
      shoeMaxKm: shoeMaxKm,
      shoeNeedsReplacement: shoeNeedsReplacement,
    );
  }
}
