import 'package:flutter_test/flutter_test.dart';
import 'package:runcare_app/core/biometrics/biometrics_calculator.dart';
import 'package:runcare_app/core/coaching/coaching_engine.dart';
import 'package:runcare_app/core/location/kalman_filter.dart';
import 'package:runcare_app/core/storage/local_store.dart';

RunSession _makeRun({
  required String id,
  required DateTime startedAt,
  required double distanceKm,
  int durationSeconds = 1800,
  Map<int, int>? hrZoneSeconds,
}) {
  return RunSession(
    id: id,
    startedAt: startedAt,
    durationSeconds: durationSeconds,
    distanceMeters: distanceKm * 1000.0,
    avgHrBpm: 145,
    maxHrBpm: 162,
    avgCadenceSpm: 174,
    caloriesKcal: 350,
    hrZoneSeconds: hrZoneSeconds ?? const {1: 300, 2: 1200, 3: 300},
    route: const <GpsCoordinate>[],
  );
}

void main() {
  const defaultProfile = RunnerProfile(
    displayName: 'Minh',
    weightKg: 68.0,
    heightCm: 172.0,
    age: 30,
    sex: BiologicalSex.male,
    hrRest: 60,
  );

  final referenceNow = DateTime(2026, 12, 5, 8, 0);

  group('CoachingEngine.analyze', () {
    test(
      'empty runs returns 0.0 km and encouraging Easy Zone 2 recommendation',
      () {
        final biometrics = BiometricsCalculator.evaluate(
          weightKg: defaultProfile.weightKg,
          heightCm: defaultProfile.heightCm,
          age: defaultProfile.age,
          sex: defaultProfile.sex,
          hrRest: defaultProfile.hrRest,
        );
        final z2 = biometrics.zones[1];

        final report = CoachingEngine.analyze(
          runs: const [],
          profile: defaultProfile,
          now: referenceNow,
        );

        expect(report.weeklyDistanceKm, 0.0);
        expect(report.weeklyGoalKm, 35.0);
        expect(report.weeklyRunCount, 0);
        expect(report.avgPaceFormatted, '--:--');
        expect(report.easyPercent, 80);
        expect(report.hardPercent, 20);
        expect(report.acwr, 0.0);
        expect(report.isOverloadRisk, isFalse);
        expect(report.todayTargetZone, 2);
        expect(report.todayDurationMin, 30);
        expect(report.todayWorkoutTitleEn, contains('Easy'));
        expect(report.todayHrRange, '${z2.minBpm}-${z2.maxBpm} bpm');
        expect(report.shoeUsedKm, 310.0);
        expect(report.shoeNeedsReplacement, isFalse);
      },
    );

    test(
      'normal 80/20 easy run prescribes Easy Aerobic Base when < 2 runs and Tempo when >= 2 runs',
      () {
        final biometrics = BiometricsCalculator.evaluate(
          weightKg: defaultProfile.weightKg,
          heightCm: defaultProfile.heightCm,
          age: defaultProfile.age,
          sex: defaultProfile.sex,
          hrRest: defaultProfile.hrRest,
        );
        final z2 = biometrics.zones[1];
        final z3 = biometrics.zones[2];
        final z4 = biometrics.zones[3];

        // Single 6 km easy run in the last 7 days (85% Zone 1-2, 15% Zone 3-5)
        final singleRunReport = CoachingEngine.analyze(
          runs: [
            _makeRun(
              id: 'r1',
              startedAt: referenceNow.subtract(const Duration(days: 2)),
              distanceKm: 6.0,
              durationSeconds: 2160, // 6:00/km
              hrZoneSeconds: const {1: 360, 2: 1476, 3: 324},
            ),
          ],
          profile: defaultProfile,
          now: referenceNow,
        );

        expect(singleRunReport.weeklyDistanceKm, 6.0);
        expect(singleRunReport.weeklyRunCount, 1);
        expect(singleRunReport.avgPaceFormatted, '6:00');
        expect(singleRunReport.easyPercent, 85);
        expect(singleRunReport.hardPercent, 15);
        expect(singleRunReport.isOverloadRisk, isFalse);
        expect(singleRunReport.todayTargetZone, 2);
        expect(singleRunReport.todayDurationMin, 30);
        expect(singleRunReport.todayHrRange, '${z2.minBpm}-${z2.maxBpm} bpm');

        // Two steady easy runs this week + consistent prior 3-week history -> Tempo/Threshold
        final tempoReadyReport = CoachingEngine.analyze(
          runs: [
            _makeRun(
              id: 'w0-1',
              startedAt: referenceNow.subtract(const Duration(days: 1)),
              distanceKm: 7.0,
              durationSeconds: 2520,
              hrZoneSeconds: const {1: 400, 2: 1700, 3: 420},
            ),
            _makeRun(
              id: 'w0-2',
              startedAt: referenceNow.subtract(const Duration(days: 4)),
              distanceKm: 8.0,
              durationSeconds: 2880,
              hrZoneSeconds: const {1: 500, 2: 1900, 3: 480},
            ),
            _makeRun(
              id: 'w1',
              startedAt: referenceNow.subtract(const Duration(days: 10)),
              distanceKm: 15.0,
            ),
            _makeRun(
              id: 'w2',
              startedAt: referenceNow.subtract(const Duration(days: 17)),
              distanceKm: 15.0,
            ),
            _makeRun(
              id: 'w3',
              startedAt: referenceNow.subtract(const Duration(days: 24)),
              distanceKm: 15.0,
            ),
          ],
          profile: defaultProfile,
          now: referenceNow,
        );

        expect(tempoReadyReport.weeklyDistanceKm, 15.0);
        expect(tempoReadyReport.weeklyRunCount, 2);
        expect(tempoReadyReport.easyPercent, greaterThanOrEqualTo(78));
        expect(tempoReadyReport.acwr, 1.0);
        expect(tempoReadyReport.isOverloadRisk, isFalse);
        expect(tempoReadyReport.todayTargetZone, 3);
        expect(tempoReadyReport.todayDurationMin, 30);
        expect(tempoReadyReport.todayWorkoutTitleEn, contains('Tempo'));
        expect(tempoReadyReport.todayHrRange, '${z3.minBpm}-${z4.maxBpm} bpm');
      },
    );

    test('overload risk with ACWR > 1.3 triggers 25 min Recovery Run', () {
      final biometrics = BiometricsCalculator.evaluate(
        weightKg: defaultProfile.weightKg,
        heightCm: defaultProfile.heightCm,
        age: defaultProfile.age,
        sex: defaultProfile.sex,
        hrRest: defaultProfile.hrRest,
      );
      final z1 = biometrics.zones[0];
      final z2 = biometrics.zones[1];

      // Acute 7d = 30 km; Prior 21d = 30 km (10 km/wk); 28d total = 60 km -> chronic avg = 15 km/wk
      // ACWR = 30 / 15 = 2.0 > 1.3
      final report = CoachingEngine.analyze(
        runs: [
          _makeRun(
            id: 'acute-1',
            startedAt: referenceNow.subtract(const Duration(days: 1)),
            distanceKm: 15.0,
            hrZoneSeconds: const {1: 400, 2: 2600, 3: 600},
          ),
          _makeRun(
            id: 'acute-2',
            startedAt: referenceNow.subtract(const Duration(days: 3)),
            distanceKm: 15.0,
            hrZoneSeconds: const {1: 400, 2: 2600, 3: 600},
          ),
          _makeRun(
            id: 'prior-1',
            startedAt: referenceNow.subtract(const Duration(days: 10)),
            distanceKm: 10.0,
          ),
          _makeRun(
            id: 'prior-2',
            startedAt: referenceNow.subtract(const Duration(days: 18)),
            distanceKm: 10.0,
          ),
          _makeRun(
            id: 'prior-3',
            startedAt: referenceNow.subtract(const Duration(days: 25)),
            distanceKm: 10.0,
          ),
        ],
        profile: defaultProfile,
        now: referenceNow,
      );

      expect(report.acwr, 2.0);
      expect(report.acwr, greaterThan(1.3));
      expect(report.isOverloadRisk, isTrue);
      expect(report.todayWorkoutTitleEn, 'Recovery Run');
      expect(report.todayTargetZone, 1);
      expect(report.todayDurationMin, 25);
      expect(report.todayHrRange, '${z1.minBpm}-${z2.maxBpm} bpm');
    });

    test('shoe mileage > 500 km triggers shoeNeedsReplacement alert', () {
      final report = CoachingEngine.analyze(
        runs: [
          _makeRun(
            id: 'long-1',
            startedAt: referenceNow.subtract(const Duration(days: 2)),
            distanceKm: 25.0,
          ),
        ],
        profile: defaultProfile,
        baseShoeKm: 485.0,
        shoeMaxKm: 600.0,
        now: referenceNow,
      );

      expect(report.shoeUsedKm, 510.0);
      expect(report.shoeMaxKm, 600.0);
      expect(report.shoeNeedsReplacement, isTrue);
    });
  });
}
