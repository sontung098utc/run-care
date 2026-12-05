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
  bool _useSimulator = true; // Easy indoors testing; switchable to Real GPS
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

  // Default Hanoi Hoan Kiem Lake coordinates for simulator / initial map view
  double _simLat = 21.0285;
  double _simLng = 105.8542;
  double _simAngle = 0.0;

  @override
  void dispose() {
    _timer?.cancel();
    _gpsSub?.cancel();
    _audioCoach.stop();
    super.dispose();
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
      _hrSamples.clear();
      _zoneSeconds.updateAll((_, _) => 0);
      _route.clear();
      _startedAt = DateTime.now();
      _simLat = 21.0285;
      _simLng = 105.8542;
      _simAngle = 0.0;
    });

    if (!_useSimulator) {
      await _startRealGps();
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
          );
          _cadenceSpm = 172 + (_elapsedSeconds % 5);
        } else {
          _cadenceSpm = 168 + (_elapsedSeconds % 6);
        }

        _currentHr =
            widget.liveWatchHrBpm ??
            (136 + (math.sin(_elapsedSeconds / 15.0) * 14).round());
        _hrSamples.add(_currentHr);
        final z = _zoneForHr(_currentHr);
        _zoneSeconds[z] = (_zoneSeconds[z] ?? 0) + 1;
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

  Future<void> _startRealGps() async {
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        if (mounted) {
          setState(() => _useSimulator = true);
        }
        return;
      }

      _gpsSub =
          Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.bestForNavigation,
              distanceFilter: 3,
            ),
          ).listen((pos) {
            if (_isPaused || !_isRunning) return;
            setState(() {
              _ingestCoordinate(
                GpsCoordinate(
                  latitude: pos.latitude,
                  longitude: pos.longitude,
                  accuracyMeters: pos.accuracy,
                  timestamp: DateTime.now(),
                ),
              );
            });
          });
    } catch (_) {
      if (mounted) setState(() => _useSimulator = true);
    }
  }

  void _ingestCoordinate(GpsCoordinate raw) {
    final smoothed = _kalman.process(raw);
    if (_route.isNotEmpty) {
      final prev = _route.last;
      final seg = RunMath.haversineMeters(
        prev.latitude,
        prev.longitude,
        smoothed.latitude,
        smoothed.longitude,
      );
      if (seg >= 0.5 && seg < 80) {
        _distanceMeters += seg;
      }
    }
    _route.add(smoothed);
    try {
      _mapController.move(LatLng(smoothed.latitude, smoothed.longitude), 16.5);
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
              '${l10n.heartRateLabel}: ${session.avgHrBpm} bpm (Max ${session.maxHrBpm})',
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
    final polyPoints = _route
        .map((c) => LatLng(c.latitude, c.longitude))
        .toList();
    final center = polyPoints.isNotEmpty
        ? polyPoints.last
        : const LatLng(21.0285, 105.8542);
    final currentZone = _currentHr > 0 ? _zoneForHr(_currentHr) : 0;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: SwitchListTile(
            dense: true,
            title: Text(
              _useSimulator ? l10n.simModeLabel : l10n.realGpsLabel,
              style: const TextStyle(fontSize: 13),
            ),
            value: _useSimulator,
            onChanged: _isRunning
                ? null
                : (v) => setState(() => _useSimulator = v),
          ),
        ),
        SizedBox(
          height: 210,
          child: FlutterMap(
            mapController: _mapController,
            options: MapOptions(initialCenter: center, initialZoom: 16.0),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.runcare.runcare_app',
              ),
              if (polyPoints.length >= 2)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: polyPoints,
                      strokeWidth: 4.5,
                      color: accentPrimary,
                    ),
                  ],
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(14),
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
                      _currentHr > 0 ? '$_currentHr bpm' : '-- bpm',
                      accent: AppTheme.hrRed,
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
      ],
    );
  }

  Widget _statBox(String label, String value, {Color? accent}) {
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
          ],
        ),
      ),
    );
  }
}
