import 'package:flutter_test/flutter_test.dart';
import 'package:runcare_app/core/audio/audio_coach_service.dart';
import 'package:runcare_app/core/location/kalman_filter.dart';
import 'package:runcare_app/core/location/privacy_zone.dart';

/// Generates a straight northbound GPS route starting at Ho Chi Minh City
/// (~10.7769, 106.7009) with [pointCount] points spaced ~[stepMeters] apart.
List<GpsCoordinate> _buildStraightRoute({
  required int pointCount,
  required double stepMeters,
}) {
  // 1 degree of latitude is ~111,194.9 meters.
  const metersPerDegreeLat = 111194.92664455873;
  final latStep = stepMeters / metersPerDegreeLat;
  final baseTime = DateTime.utc(2026, 1, 1, 6, 0, 0);

  return List<GpsCoordinate>.generate(
    pointCount,
    (i) => GpsCoordinate(
      latitude: 10.7769 + i * latStep,
      longitude: 106.7009,
      accuracyMeters: 4.0,
      timestamp: baseTime.add(Duration(seconds: i * 3)),
    ),
  );
}

double _totalDistanceMeters(List<GpsCoordinate> route) {
  double total = 0.0;
  for (int i = 1; i < route.length; i++) {
    total += RunMath.haversineMeters(
      route[i - 1].latitude,
      route[i - 1].longitude,
      route[i].latitude,
      route[i].longitude,
    );
  }
  return total;
}

void main() {
  group('PrivacyZone.trimStartAndEnd', () {
    test(
      'trims ~200m from start and end of a ~1000m route, preserving ~600m middle',
      () {
        // 101 points spaced 10m apart = ~1000m total route.
        final route = _buildStraightRoute(pointCount: 101, stepMeters: 10.0);
        final originalDistance = _totalDistanceMeters(route);
        expect(originalDistance, closeTo(1000.0, 5.0));

        final trimmed = PrivacyZone.trimStartAndEnd(route, radiusMeters: 200.0);

        expect(trimmed.length, lessThan(route.length));
        expect(trimmed.length, greaterThanOrEqualTo(2));

        // Start and end home coordinates must be trimmed away.
        final distFromStart = RunMath.haversineMeters(
          route.first.latitude,
          route.first.longitude,
          trimmed.first.latitude,
          trimmed.first.longitude,
        );
        final distFromEnd = RunMath.haversineMeters(
          route.last.latitude,
          route.last.longitude,
          trimmed.last.latitude,
          trimmed.last.longitude,
        );
        expect(distFromStart, greaterThanOrEqualTo(200.0));
        expect(distFromEnd, greaterThanOrEqualTo(200.0));

        // Middle segment should be ~600m.
        final trimmedDistance = _totalDistanceMeters(trimmed);
        expect(trimmedDistance, closeTo(600.0, 25.0));
      },
    );

    test('safely preserves a short 100m test run without returning empty', () {
      // 11 points spaced 10m apart = ~100m total route.
      final shortRoute = _buildStraightRoute(pointCount: 11, stepMeters: 10.0);
      expect(_totalDistanceMeters(shortRoute), closeTo(100.0, 2.0));

      final result = PrivacyZone.trimStartAndEnd(
        shortRoute,
        radiusMeters: 200.0,
      );

      expect(result, isNotEmpty);
      expect(result.length, equals(shortRoute.length));
      expect(result.first.latitude, equals(shortRoute.first.latitude));
      expect(result.last.latitude, equals(shortRoute.last.latitude));
    });

    test(
      'preserves route unchanged when < 4 points, radius <= 0, or < 400m',
      () {
        final tinyRoute = _buildStraightRoute(pointCount: 3, stepMeters: 500.0);
        expect(
          PrivacyZone.trimStartAndEnd(tinyRoute, radiusMeters: 200.0),
          equals(tinyRoute),
        );

        final normalRoute = _buildStraightRoute(
          pointCount: 101,
          stepMeters: 10.0,
        );
        expect(
          PrivacyZone.trimStartAndEnd(normalRoute, radiusMeters: 0.0),
          equals(normalRoute),
        );

        // ~380m route: trimming 200m from both ends would leave < 2 points.
        final borderlineRoute = _buildStraightRoute(
          pointCount: 39,
          stepMeters: 10.0,
        );
        expect(
          PrivacyZone.trimStartAndEnd(borderlineRoute, radiusMeters: 200.0),
          equals(borderlineRoute),
        );
      },
    );
  });

  group('AudioCoachService', () {
    test(
      'formCueForMinute returns 4 distinct non-empty EN and VI coaching cues',
      () {
        final enCues = <String>{};
        final viCues = <String>{};

        for (int minute = 0; minute < 4; minute++) {
          final en = AudioCoachService.formCueForMinute(
            minute * 60,
            isVi: false,
          );
          final vi = AudioCoachService.formCueForMinute(
            minute * 60,
            isVi: true,
          );

          expect(en.trim(), isNotEmpty);
          expect(vi.trim(), isNotEmpty);
          expect(en, isNot(equals(vi)));

          enCues.add(en);
          viCues.add(vi);
        }

        expect(enCues.length, equals(4));
        expect(viCues.length, equals(4));

        // Minute 4 wraps back to minute 0 cue.
        expect(
          AudioCoachService.formCueForMinute(240, isVi: false),
          equals(AudioCoachService.formCueForMinute(0, isVi: false)),
        );
        expect(
          AudioCoachService.formCueForMinute(240, isVi: true),
          equals(AudioCoachService.formCueForMinute(0, isVi: true)),
        );
      },
    );

    test(
      'speakCue and stop fail gracefully without throwing in test environment',
      () async {
        final service = AudioCoachService();
        await expectLater(
          service.speakCue(
            text: AudioCoachService.formCueForMinute(0, isVi: true),
            languageCode: 'vi',
          ),
          completes,
        );
        await expectLater(
          service.speakCue(
            text: AudioCoachService.formCueForMinute(60, isVi: false),
            languageCode: 'en',
          ),
          completes,
        );
        await expectLater(service.stop(), completes);
      },
    );
  });
}
