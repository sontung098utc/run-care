import 'kalman_filter.dart';

/// Strava-style GPS Privacy Zone utility that masks the start and end of an
/// outdoor run route (e.g., home or workplace) within a configurable radius.
class PrivacyZone {
  const PrivacyZone._();

  /// Trims GPS points from the beginning and end of [route] until the
  /// cumulative distance from each endpoint reaches at least [radiusMeters].
  ///
  /// Safety fallbacks:
  /// - If [route] has fewer than 4 points or [radiusMeters] <= 0, returns
  ///   [route] unchanged.
  /// - If trimming would leave fewer than 2 points (e.g. a short run under
  ///   2x [radiusMeters]), returns [route] unchanged so short runs never lose
  ///   their recorded path.
  static List<GpsCoordinate> trimStartAndEnd(
    List<GpsCoordinate> route, {
    double radiusMeters = 200.0,
  }) {
    if (route.length < 4 || radiusMeters <= 0) {
      return route;
    }

    double startDistance = 0.0;
    int startIndex = 0;
    for (int i = 1; i < route.length; i++) {
      startDistance += RunMath.haversineMeters(
        route[i - 1].latitude,
        route[i - 1].longitude,
        route[i].latitude,
        route[i].longitude,
      );
      if (startDistance >= radiusMeters) {
        startIndex = i;
        break;
      }
    }
    if (startDistance < radiusMeters) {
      return route;
    }

    double endDistance = 0.0;
    int endIndex = route.length - 1;
    for (int i = route.length - 2; i >= 0; i--) {
      endDistance += RunMath.haversineMeters(
        route[i + 1].latitude,
        route[i + 1].longitude,
        route[i].latitude,
        route[i].longitude,
      );
      if (endDistance >= radiusMeters) {
        endIndex = i;
        break;
      }
    }
    if (endDistance < radiusMeters) {
      return route;
    }

    if (endIndex - startIndex + 1 < 2) {
      return route;
    }

    return route.sublist(startIndex, endIndex + 1);
  }
}
