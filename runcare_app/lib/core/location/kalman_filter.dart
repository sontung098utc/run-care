import 'dart:math' as math;

class GpsCoordinate {
  final double latitude;
  final double longitude;
  final double accuracyMeters;
  final DateTime timestamp;

  const GpsCoordinate({
    required this.latitude,
    required this.longitude,
    this.accuracyMeters = 5.0,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'lat': latitude,
    'lng': longitude,
    'acc': accuracyMeters,
    'ts': timestamp.toIso8601String(),
  };

  factory GpsCoordinate.fromJson(Map<String, dynamic> json) => GpsCoordinate(
    latitude: (json['lat'] as num).toDouble(),
    longitude: (json['lng'] as num).toDouble(),
    accuracyMeters: (json['acc'] as num?)?.toDouble() ?? 5.0,
    timestamp: DateTime.parse(json['ts'] as String),
  );
}

/// Lightweight 2D Kalman Filter for smoothing noisy mobile GPS coordinates
/// during outdoor running (reduces urban-canyon & tree-cover GPS drift).
class GpsKalmanFilter {
  final double qMetersPerSecond;
  double _variance = -1.0;
  double _lat = 0.0;
  double _lng = 0.0;
  int _timestampMs = 0;

  GpsKalmanFilter({this.qMetersPerSecond = 3.0});

  GpsCoordinate process(GpsCoordinate raw) {
    final accuracy = raw.accuracyMeters < 1.0 ? 1.0 : raw.accuracyMeters;
    final tsMs = raw.timestamp.millisecondsSinceEpoch;

    if (_variance < 0) {
      _timestampMs = tsMs;
      _lat = raw.latitude;
      _lng = raw.longitude;
      _variance = accuracy * accuracy;
    } else {
      final dtMs = tsMs - _timestampMs;
      if (dtMs > 0) {
        _variance += (dtMs / 1000.0) * qMetersPerSecond * qMetersPerSecond;
        _timestampMs = tsMs;
      }
      final k = _variance / (_variance + accuracy * accuracy);
      _lat += k * (raw.latitude - _lat);
      _lng += k * (raw.longitude - _lng);
      _variance = (1.0 - k) * _variance;
    }

    return GpsCoordinate(
      latitude: _lat,
      longitude: _lng,
      accuracyMeters: math.sqrt(_variance),
      timestamp: raw.timestamp,
    );
  }

  void reset() {
    _variance = -1.0;
  }
}

class RunMath {
  static const double _earthRadiusMeters = 6371000.0;

  /// Calculates great-circle distance between two WGS84 coordinates in meters.
  static double haversineMeters(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    final dLat = _toRadians(lat2 - lat1);
    final dLng = _toRadians(lng2 - lng1);
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(lat1)) *
            math.cos(_toRadians(lat2)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return _earthRadiusMeters * c;
  }

  static double _toRadians(double deg) => deg * (math.pi / 180.0);

  /// Formats pace in `M:SS` per km (e.g. `5:30`). Returns `--:--` if too slow/zero.
  static String formatPace(double distanceMeters, int durationSeconds) {
    if (distanceMeters < 10 || durationSeconds <= 0) return '--:--';
    final secPerKm = (durationSeconds / (distanceMeters / 1000.0)).round();
    if (secPerKm > 1800 || secPerKm < 120) return '--:--';
    final mins = secPerKm ~/ 60;
    final secs = secPerKm % 60;
    return '$mins:${secs.toString().padLeft(2, '0')}';
  }

  static String formatDuration(int totalSeconds) {
    final h = totalSeconds ~/ 3600;
    final m = (totalSeconds % 3600) ~/ 60;
    final s = totalSeconds % 60;
    if (h > 0) {
      return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  /// Estimates calories burned during running (~1.036 kcal * weightKg * km).
  static double estimateCalories(double weightKg, double distanceMeters) {
    return double.parse(
      (weightKg * (distanceMeters / 1000.0) * 1.036).toStringAsFixed(0),
    );
  }
}
