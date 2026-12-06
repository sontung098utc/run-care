import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:runcare_app/core/audio/audio_coach_service.dart';
import 'package:runcare_app/core/biometrics/biometrics_calculator.dart';
import 'package:runcare_app/core/location/kalman_filter.dart';
import 'package:runcare_app/core/location/privacy_zone.dart';
import 'package:runcare_app/core/storage/local_store.dart';
import 'package:runcare_app/core/theme/app_theme.dart';
import 'package:runcare_app/l10n/app_localizations.dart';

enum _MapStyle { dark, modern, satellite }

class RunTrackerScreen extends StatefulWidget {
  final RunnerProfile profile;
  final Locale locale;
  final int? liveWatchHrBpm;
  final ValueChanged<RunSession> onSaveRun;

  const RunTrackerScreen({
    super.key,
    required this.profile,
    required this.locale,
    this.liveWatchHrBpm,
    required this.onSaveRun,
  });

  @override
  State<RunTrackerScreen> createState() => _RunTrackerScreenState();
}

class _RunTrackerScreenState extends State<RunTrackerScreen> {
  final _kalman = GpsKalmanFilter();
  final _mapController = MapController();
  final _audioCoach = AudioCoachService();

  bool _isRunning = false;
  bool _isPaused = false;
  bool _useSimulator = false; // Real Outdoor GPS is the default
  Timer? _timer;
  StreamSubscription<Position>? _gpsSub;

  int _elapsedSeconds = 0;
  double _distanceMeters = 0.0;
  int _currentHr = 0;
  int _cadenceSpm = 0;
  final List<int> _hrSamples = [];
  final Map<int, int> _zoneSeconds = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
  final List<GpsCoordinate> _route = [];
  DateTime? _startedAt;

  // Live GPS state
  LatLng? _currentLocation;
  double? _gpsAccuracyMeters;
  double _currentSpeedMps = 0.0;
  DateTime? _lastGpsMoveAt;
  bool _locating = false;
  bool _permissionDenied = false;
  _MapStyle? _mapStyleOverride;

  // Default Hanoi Hoan Kiem Lake coordinates used ONLY when Simulator mode is ON
  // or before the first real GPS fix arrives.
  double _simLat = 21.0285;
  double _simLng = 105.8542;
  double _simAngle = 0.0;

  @override
  void initState() {
    super.initState();
    _locateMe(showErrorSnackbar: false);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _gpsSub?.cancel();
    _audioCoach.stop();
    super.dispose();
  }

  Future<void> _locateMe({bool showErrorSnackbar = true}) async {
    if (_locating) return;
    if (showErrorSnackbar && mounted) {
      setState(() => _locating = true);
    }
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          setState(() => _permissionDenied = true);
          if (showErrorSnackbar) {
            _showLocationPermissionSnackbar(serviceDisabled: true);
          }
        }
        return;
      }

      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        if (mounted) {
          setState(() => _permissionDenied = true);
          if (showErrorSnackbar) {
            _showLocationPermissionSnackbar(
              deniedForever: perm == LocationPermission.deniedForever,
            );
          }
        }
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
          timeLimit: Duration(seconds: 10),
        ),
      );
      if (!mounted) return;
      final latLng = LatLng(pos.latitude, pos.longitude);
      setState(() {
        _permissionDenied = false;
        _currentLocation = latLng;
        _gpsAccuracyMeters = pos.accuracy;
        _currentSpeedMps = pos.speed.isFinite && pos.speed >= 0
            ? pos.speed
            : 0.0;
      });
      try {
        _mapController.move(latLng, 16.5);
      } catch (_) {}
    } catch (_) {
      // Gracefully ignore platform channel / timeout errors (e.g. unit tests)
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _showLocationPermissionSnackbar({
    bool deniedForever = false,
    bool serviceDisabled = false,
  }) {
    if (!mounted) return;
    final isVi = widget.locale.languageCode == 'vi';
    final msg = serviceDisabled
        ? (isVi
              ? 'Vui lòng bật Dịch vụ định vị (GPS) trên iPhone trong Cài đặt.'
              : 'Please enable Location Services (GPS) in iPhone Settings.')
        : (isVi
              ? 'Chưa có quyền GPS. Vui lòng bật Quyền vị trí cho RunCare trong Cài đặt iPhone.'
              : 'Location permission required. Please enable Location access for RunCare in iPhone Settings.');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: isVi ? 'Cài đặt' : 'Settings',
          onPressed: () {
            if (serviceDisabled) {
              Geolocator.openLocationSettings();
            } else if (deniedForever) {
              Geolocator.openAppSettings();
            } else {
              _locateMe(showErrorSnackbar: true);
            }
          },
        ),
      ),
    );
  }

  int _zoneForHr(int bpm) {
    final bio = BiometricsCalculator.evaluate(
      weightKg: widget.profile.weightKg,
      heightCm: widget.profile.heightCm,
      age: widget.profile.age,
      sex: widget.profile.sex,
      hrRest: widget.profile.hrRest,
    );
    for (final z in bio.zones) {
      if (bpm <= z.maxBpm) return z.zone;
    }
    return 5;
  }

  Future<void> _startRun() async {
    _kalman.reset();
    setState(() {
      _isRunning = true;
      _isPaused = false;
      _elapsedSeconds = 0;
      _distanceMeters = 0.0;
      _currentHr = 0;
      _cadenceSpm = 0;
      _currentSpeedMps = 0.0;
      _lastGpsMoveAt = null;
      _hrSamples.clear();
      _zoneSeconds.updateAll((_, _) => 0);
      _route.clear();
      _startedAt = DateTime.now();
      _simLat = 21.0285;
      _simLng = 105.8542;
      _simAngle = 0.0;
    });

    if (!_useSimulator) {
      final gpsStarted = await _startRealGps();
      if (!gpsStarted) {
        if (mounted) {
          setState(() {
            _isRunning = false;
            _isPaused = false;
          });
        }
        return;
      }
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_isPaused) return;
      setState(() {
        _elapsedSeconds++;
        if (_useSimulator) {
          _simAngle += 0.08;
          _simLat += math.cos(_simAngle) * 0.000028;
          _simLng += math.sin(_simAngle) * 0.000028;
          _ingestCoordinate(
            GpsCoordinate(
              latitude: _simLat,
              longitude: _simLng,
              accuracyMeters: 4.0,
              timestamp: DateTime.now(),
            ),
            speedMps: 2.8,
            isSimulated: true,
          );
          _cadenceSpm = 172 + (_elapsedSeconds % 5);
          _currentHr =
              widget.liveWatchHrBpm ??
              (136 + (math.sin(_elapsedSeconds / 15.0) * 14).round());
          _hrSamples.add(_currentHr);
          final z = _zoneForHr(_currentHr);
          _zoneSeconds[z] = (_zoneSeconds[z] ?? 0) + 1;
        } else {
          // Real GPS mode: never invent fake cadence when sitting still
          final isRecentlyMoving =
              _lastGpsMoveAt != null &&
              DateTime.now().difference(_lastGpsMoveAt!).inSeconds <= 5;
          if (!isRecentlyMoving || _currentSpeedMps < 0.5) {
            _cadenceSpm = 0;
          } else {
            _cadenceSpm = (145 + (_currentSpeedMps * 10)).round().clamp(
              150,
              195,
            );
          }

          // Real GPS mode: never invent fake HR if no watch is connected
          final liveHr = widget.liveWatchHrBpm;
          if (liveHr != null && liveHr > 0) {
            _currentHr = liveHr;
            _hrSamples.add(_currentHr);
            final z = _zoneForHr(_currentHr);
            _zoneSeconds[z] = (_zoneSeconds[z] ?? 0) + 1;
          } else {
            _currentHr = 0;
          }
        }
      });

      if (_elapsedSeconds > 0 &&
          _elapsedSeconds % 60 == 0 &&
          widget.profile.audioCoachEnabled) {
        final isVi = widget.locale.languageCode == 'vi';
        final cue = AudioCoachService.formCueForMinute(
          _elapsedSeconds,
          isVi: isVi,
        );
        _audioCoach.speakCue(
          text: cue,
          languageCode: widget.locale.languageCode,
        );
      }
    });
  }

  Future<bool> _startRealGps() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          setState(() => _permissionDenied = true);
          _showLocationPermissionSnackbar(serviceDisabled: true);
        }
        return false;
      }

      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        if (mounted) {
          setState(() => _permissionDenied = true);
          _showLocationPermissionSnackbar(
            deniedForever: perm == LocationPermission.deniedForever,
          );
        }
        return false;
      }

      if (mounted) setState(() => _permissionDenied = false);

      await _gpsSub?.cancel();
      _gpsSub =
          Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.bestForNavigation,
              distanceFilter: 3,
            ),
          ).listen((pos) {
            if (_isPaused || !_isRunning || !mounted) return;
            final speed = pos.speed.isFinite && pos.speed >= 0
                ? pos.speed
                : 0.0;
            setState(() {
              _gpsAccuracyMeters = pos.accuracy;
              _currentSpeedMps = speed;
              // Reject low-accuracy GPS fixes to prevent stationary indoor drift
              if (pos.accuracy > 25.0) return;

              _ingestCoordinate(
                GpsCoordinate(
                  latitude: pos.latitude,
                  longitude: pos.longitude,
                  accuracyMeters: pos.accuracy,
                  timestamp: DateTime.now(),
                ),
                speedMps: speed,
                isSimulated: false,
              );
            });
          });
      return true;
    } catch (_) {
      if (mounted) {
        setState(() => _permissionDenied = true);
        _showLocationPermissionSnackbar();
      }
      return false;
    }
  }

  void _ingestCoordinate(
    GpsCoordinate raw, {
    double speedMps = 0.0,
    bool isSimulated = false,
  }) {
    if (!isSimulated && raw.accuracyMeters > 25.0) return;

    final smoothed = _kalman.process(raw);
    final smoothedLatLng = LatLng(smoothed.latitude, smoothed.longitude);
    _currentLocation = smoothedLatLng;

    if (_route.isEmpty) {
      _route.add(smoothed);
    } else {
      final prev = _route.last;
      final seg = RunMath.haversineMeters(
        prev.latitude,
        prev.longitude,
        smoothed.latitude,
        smoothed.longitude,
      );
      if (isSimulated) {
        if (seg >= 0.5 && seg < 80) {
          _distanceMeters += seg;
          _route.add(smoothed);
        }
      } else {
        // Strict stationary drift filter for real outdoor GPS
        if (seg >= 3.0 && seg < 60.0 && (speedMps >= 0.5 || seg >= 6.0)) {
          _distanceMeters += seg;
          _route.add(smoothed);
          _lastGpsMoveAt = DateTime.now();
        }
      }
    }

    try {
      _mapController.move(smoothedLatLng, 16.5);
    } catch (_) {}
  }

  void _finishAndSave() {
    _timer?.cancel();
    _gpsSub?.cancel();
    _audioCoach.stop();
    final avgHr = _hrSamples.isEmpty
        ? 0
        : (_hrSamples.reduce((a, b) => a + b) / _hrSamples.length).round();
    final maxHr = _hrSamples.isEmpty
        ? 0
        : _hrSamples.reduce((a, b) => a > b ? a : b);

    final savedRoute = widget.profile.privacyZoneEnabled
        ? PrivacyZone.trimStartAndEnd(_route)
        : List<GpsCoordinate>.from(_route);

    final session = RunSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      startedAt: _startedAt ?? DateTime.now(),
      durationSeconds: _elapsedSeconds,
      distanceMeters: _distanceMeters,
      avgHrBpm: avgHr,
      maxHrBpm: maxHr,
      avgCadenceSpm: _cadenceSpm,
      caloriesKcal: RunMath.estimateCalories(
        widget.profile.weightKg,
        _distanceMeters,
      ),
      hrZoneSeconds: Map<int, int>.from(_zoneSeconds),
      route: savedRoute,
      isSimulated: _useSimulator,
    );

    widget.onSaveRun(session);
    setState(() {
      _isRunning = false;
      _isPaused = false;
    });

    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.runSummaryTitle,
              style: Theme.of(
                ctx,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              '${l10n.distanceLabel}: ${(session.distanceMeters / 1000).toStringAsFixed(2)} km • '
              '${l10n.durationLabel}: ${RunMath.formatDuration(session.durationSeconds)}',
            ),
            Text(
              '${l10n.paceLabel}: ${RunMath.formatPace(session.distanceMeters, session.durationSeconds)} /km • '
              '${l10n.heartRateLabel}: ${session.avgHrBpm > 0 ? "${session.avgHrBpm} bpm (Max ${session.maxHrBpm})" : "-- bpm"}',
            ),
            Text('Calories: ${session.caloriesKcal.toInt()} kcal'),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('OK'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isVi = widget.locale.languageCode == 'vi';
    final accentPrimary = isDark ? AppTheme.voltLime : theme.colorScheme.primary;
    final activeMapStyle =
        _mapStyleOverride ?? (isDark ? _MapStyle.dark : _MapStyle.modern);
    final polyPoints = _route
        .map((c) => LatLng(c.latitude, c.longitude))
        .toList();
    final center = polyPoints.isNotEmpty
        ? polyPoints.last
        : (_currentLocation ?? const LatLng(21.0285, 105.8542));
    final activeHr = _isRunning
        ? _currentHr
        : (widget.liveWatchHrBpm ?? 0);
    final currentZone = activeHr > 0 ? _zoneForHr(activeHr) : 0;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: SwitchListTile(
            dense: true,
            title: Text(
              _useSimulator ? l10n.simModeLabel : l10n.realGpsLabel,
              style: const TextStyle(fontSize: 13),
            ),
            value: _useSimulator,
            onChanged: _isRunning
                ? null
                : (v) {
                    setState(() => _useSimulator = v);
                    if (!v) {
                      _locateMe(showErrorSnackbar: false);
                    }
                  },
          ),
        ),
        if (_permissionDenied && !_useSimulator)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 6),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.hrRed.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppTheme.hrRed.withValues(alpha: 0.45),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.location_off_rounded,
                  size: 16,
                  color: AppTheme.hrRed,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isVi
                        ? 'Cần quyền Vị trí (GPS) trong Cài đặt iPhone để theo dõi ngoài trời.'
                        : 'Enable Location Permission in iPhone Settings for outdoor GPS tracking.',
                    style: const TextStyle(fontSize: 11.5),
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  onPressed: () => Geolocator.openAppSettings(),
                  child: Text(isVi ? 'Cài đặt' : 'Settings'),
                ),
              ],
            ),
          ),
        Container(
          height: 260,
          margin: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.12)
                  : Colors.black.withValues(alpha: 0.10),
              width: 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(17),
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: center,
                    initialZoom: 16.0,
                    backgroundColor: activeMapStyle == _MapStyle.dark
                        ? const Color(0xFF090B0E)
                        : activeMapStyle == _MapStyle.satellite
                        ? const Color(0xFF10161D)
                        : const Color(0xFFE8ECEF),
                  ),
                  children: [
                    TileLayer(
                      key: ValueKey(activeMapStyle),
                      urlTemplate: _tileUrlForStyle(activeMapStyle),
                      subdomains: activeMapStyle == _MapStyle.satellite
                          ? const []
                          : const ['a', 'b', 'c', 'd'],
                      retinaMode: activeMapStyle != _MapStyle.satellite,
                      userAgentPackageName: 'com.runcare.runcare_app',
                    ),
                    if (polyPoints.length >= 2)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: polyPoints,
                            strokeWidth: 9.0,
                            color: AppTheme.voltLime.withValues(alpha: 0.28),
                          ),
                          Polyline(
                            points: polyPoints,
                            strokeWidth: 4.5,
                            color: AppTheme.voltLime,
                          ),
                        ],
                      ),
                    if (_currentLocation != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: _currentLocation!,
                            width: 32,
                            height: 32,
                            child: Center(
                              child: Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.blueAccent.withValues(
                                    alpha: 0.28,
                                  ),
                                ),
                                child: Center(
                                  child: Container(
                                    width: 13,
                                    height: 13,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.blueAccent,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2.2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.blueAccent.withValues(
                                            alpha: 0.65,
                                          ),
                                          blurRadius: 8,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: _buildGpsStatusBadge(isVi),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: _buildMapStyleButton(activeMapStyle, isVi),
                ),
                Positioned(
                  bottom: 10,
                  right: 10,
                  child: Material(
                    color: theme.colorScheme.surface.withValues(alpha: 0.92),
                    shape: const CircleBorder(),
                    elevation: 3,
                    child: IconButton(
                      tooltip: isVi ? 'Định vị tôi' : 'Locate Me',
                      onPressed: _locating
                          ? null
                          : () => _locateMe(showErrorSnackbar: true),
                      icon: _locating
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(
                              Icons.my_location,
                              size: 20,
                              color: accentPrimary,
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
              if (_isRunning) ...[
                Builder(
                  builder: (context) {
                    final activeCue = AudioCoachService.formCueForMinute(
                      _elapsedSeconds,
                      isVi: isVi,
                    );
                    return Container(
                      padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
                      decoration: BoxDecoration(
                        color: accentPrimary.withValues(
                          alpha: isDark ? 0.12 : 0.10,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: accentPrimary.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.record_voice_over_rounded,
                            size: 18,
                            color: accentPrimary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              activeCue,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: isVi ? 'Đọc nhắc nhở' : 'Speak cue',
                            icon: Icon(
                              Icons.volume_up_rounded,
                              size: 20,
                              color: accentPrimary,
                            ),
                            onPressed: () {
                              _audioCoach.speakCue(
                                text: activeCue,
                                languageCode: widget.locale.languageCode,
                              );
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
              ],
              Row(
                children: [
                  Expanded(
                    child: _statBox(
                      l10n.distanceLabel,
                      '${(_distanceMeters / 1000).toStringAsFixed(2)} km',
                      accent: accentPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _statBox(
                      l10n.paceLabel,
                      '${RunMath.formatPace(_distanceMeters, _elapsedSeconds)} /km',
                      accent: accentPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _statBox(
                      l10n.durationLabel,
                      RunMath.formatDuration(_elapsedSeconds),
                      accent: accentPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _statBox(
                      '${l10n.heartRateLabel}${currentZone > 0 ? " (Z$currentZone)" : ""}',
                      activeHr > 0 ? '$activeHr bpm' : '-- bpm',
                      accent: AppTheme.hrRed,
                      subtitle: (!_useSimulator && widget.liveWatchHrBpm == null)
                          ? (isVi ? 'Kết nối Tetra 4' : 'Connect Tetra 4')
                          : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _statBox(
                      l10n.cadenceLabel,
                      _cadenceSpm > 0 ? '$_cadenceSpm spm' : '--',
                      accent: accentPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (!_isRunning)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _startRun,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Text(l10n.startRunBtn),
                    ),
                  ),
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => setState(() => _isPaused = !_isPaused),
                        icon: Icon(_isPaused ? Icons.play_arrow : Icons.pause),
                        label: Text(
                          _isPaused ? l10n.resumeRunBtn : l10n.pauseRunBtn,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.hrRed,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: _finishAndSave,
                        icon: const Icon(Icons.stop_rounded),
                        label: Text(l10n.finishRunBtn),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _tileUrlForStyle(_MapStyle style) {
    switch (style) {
      case _MapStyle.dark:
        return 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}@2x.png';
      case _MapStyle.modern:
        return 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}@2x.png';
      case _MapStyle.satellite:
        return 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';
    }
  }

  String _mapStyleLabel(_MapStyle style, bool isVi) {
    switch (style) {
      case _MapStyle.dark:
        return isVi ? 'Tối' : 'Dark';
      case _MapStyle.modern:
        return isVi ? 'Hiện đại' : 'Modern';
      case _MapStyle.satellite:
        return isVi ? 'Vệ tinh' : 'Satellite';
    }
  }

  void _cycleMapStyle(_MapStyle current) {
    final nextIndex = (current.index + 1) % _MapStyle.values.length;
    setState(() => _mapStyleOverride = _MapStyle.values[nextIndex]);
  }

  Widget _buildMapStyleButton(_MapStyle currentStyle, bool isVi) {
    final label = _mapStyleLabel(currentStyle, isVi);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () => _cycleMapStyle(currentStyle),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.22),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.layers_rounded,
                size: 14,
                color: AppTheme.voltLime,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGpsStatusBadge(bool isVi) {
    final Color dotColor;
    final String label;

    if (_useSimulator) {
      dotColor = AppTheme.skyBlue;
      label = isVi ? 'GPS: Mô phỏng' : 'GPS: Simulator';
    } else if (_permissionDenied) {
      dotColor = AppTheme.hrRed;
      label = isVi ? 'GPS: Chưa cấp quyền' : 'GPS: No permission';
    } else if (_gpsAccuracyMeters == null) {
      dotColor = AppTheme.hrRed;
      label = isVi ? 'GPS: Đang tìm tín hiệu...' : 'GPS: Waiting...';
    } else {
      final acc = _gpsAccuracyMeters!;
      if (acc <= 15.0) {
        dotColor = AppTheme.emerald;
      } else if (acc <= 30.0) {
        dotColor = const Color(0xFFF59E0B);
      } else {
        dotColor = AppTheme.hrRed;
      }
      label = 'GPS: ±${acc.round()}m';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: dotColor.withValues(alpha: 0.7), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: dotColor.withValues(alpha: 0.7),
                  blurRadius: 5,
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statBox(
    String label,
    String value, {
    Color? accent,
    String? subtitle,
  }) {
    final resolvedAccent = accent ?? Theme.of(context).colorScheme.primary;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        child: Column(
          children: [
            Text(label, style: const TextStyle(fontSize: 11)),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: resolvedAccent,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 9.5,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
