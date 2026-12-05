import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:runcare_app/core/location/kalman_filter.dart';
import 'package:runcare_app/core/storage/local_store.dart';

void main() {
  group('GpsKalmanFilter & RunMath', () {
    test('smooths noisy GPS jitter towards true path', () {
      final kf = GpsKalmanFilter(qMetersPerSecond: 2.0);
      final t0 = DateTime(2026, 12, 5, 6, 0, 0);

      final p1 = kf.process(
        GpsCoordinate(
          latitude: 21.0285,
          longitude: 105.8542,
          accuracyMeters: 5.0,
          timestamp: t0,
        ),
      );
      final p2 = kf.process(
        GpsCoordinate(
          latitude: 21.0295, // sudden 111m spike with poor accuracy
          longitude: 105.8542,
          accuracyMeters: 30.0,
          timestamp: t0.add(const Duration(seconds: 1)),
        ),
      );

      expect(p1.latitude, closeTo(21.0285, 1e-6));
      // Smoothed point should stay much closer to p1 than the noisy spike
      expect(p2.latitude, lessThan(21.0287));
    });

    test('computes haversine distance, pace, duration and calories', () {
      final meters = RunMath.haversineMeters(
        21.0285,
        105.8542,
        21.0375,
        105.8542,
      );
      expect(meters, closeTo(1000, 10));
      expect(RunMath.formatPace(1000, 330), '5:30');
      expect(RunMath.formatDuration(3665), '01:01:05');
      expect(RunMath.estimateCalories(70, 5000), 363);
    });
  });

  group('LocalStore Offline-First persistence', () {
    test('saves and loads RunnerProfile and RunSession', () async {
      SharedPreferences.setMockInitialValues({});
      final store = LocalStore();

      await store.saveProfile(
        const RunnerProfile(
          displayName: 'Tung Runner',
          acceptedDisclaimer: true,
          weightKg: 70,
          heightCm: 175,
          age: 28,
        ),
      );

      final loaded = await store.loadProfile();
      expect(loaded.displayName, 'Tung Runner');
      expect(loaded.acceptedDisclaimer, isTrue);

      await store.addRun(
        RunSession(
          id: 'run-1',
          startedAt: DateTime(2026, 12, 5, 7, 0),
          durationSeconds: 1800,
          distanceMeters: 5000,
          avgHrBpm: 145,
          maxHrBpm: 162,
          avgCadenceSpm: 174,
          caloriesKcal: 363,
          hrZoneSeconds: const {2: 1500, 3: 300},
          route: const [],
        ),
      );

      final runs = await store.loadRuns();
      expect(runs.length, 1);
      expect(runs.first.distanceMeters, 5000);
    });
  });
}
