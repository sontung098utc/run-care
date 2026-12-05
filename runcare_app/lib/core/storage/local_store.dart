import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:runcare_app/core/biometrics/biometrics_calculator.dart';
import 'package:runcare_app/core/location/kalman_filter.dart';

class RunnerProfile {
  final String displayName;
  final String email;
  final bool acceptedDisclaimer;
  final double weightKg;
  final double heightCm;
  final int age;
  final BiologicalSex sex;
  final int hrRest;
  final bool privacyZoneEnabled;
  final bool audioCoachEnabled;

  const RunnerProfile({
    this.displayName = 'Runner',
    this.email = '',
    this.acceptedDisclaimer = false,
    this.weightKg = 68.0,
    this.heightCm = 172.0,
    this.age = 30,
    this.sex = BiologicalSex.male,
    this.hrRest = 60,
    this.privacyZoneEnabled = true,
    this.audioCoachEnabled = true,
  });

  RunnerProfile copyWith({
    String? displayName,
    String? email,
    bool? acceptedDisclaimer,
    double? weightKg,
    double? heightCm,
    int? age,
    BiologicalSex? sex,
    int? hrRest,
    bool? privacyZoneEnabled,
    bool? audioCoachEnabled,
  }) => RunnerProfile(
    displayName: displayName ?? this.displayName,
    email: email ?? this.email,
    acceptedDisclaimer: acceptedDisclaimer ?? this.acceptedDisclaimer,
    weightKg: weightKg ?? this.weightKg,
    heightCm: heightCm ?? this.heightCm,
    age: age ?? this.age,
    sex: sex ?? this.sex,
    hrRest: hrRest ?? this.hrRest,
    privacyZoneEnabled: privacyZoneEnabled ?? this.privacyZoneEnabled,
    audioCoachEnabled: audioCoachEnabled ?? this.audioCoachEnabled,
  );

  Map<String, dynamic> toJson() => {
    'displayName': displayName,
    'email': email,
    'acceptedDisclaimer': acceptedDisclaimer,
    'weightKg': weightKg,
    'heightCm': heightCm,
    'age': age,
    'sex': sex.name,
    'hrRest': hrRest,
    'privacyZoneEnabled': privacyZoneEnabled,
    'audioCoachEnabled': audioCoachEnabled,
  };

  factory RunnerProfile.fromJson(Map<String, dynamic> json) => RunnerProfile(
    displayName: (json['displayName'] as String?) ?? 'Runner',
    email: (json['email'] as String?) ?? '',
    acceptedDisclaimer: (json['acceptedDisclaimer'] as bool?) ?? false,
    weightKg: (json['weightKg'] as num?)?.toDouble() ?? 68.0,
    heightCm: (json['heightCm'] as num?)?.toDouble() ?? 172.0,
    age: (json['age'] as num?)?.toInt() ?? 30,
    sex: json['sex'] == 'female' ? BiologicalSex.female : BiologicalSex.male,
    hrRest: (json['hrRest'] as num?)?.toInt() ?? 60,
    privacyZoneEnabled: (json['privacyZoneEnabled'] as bool?) ?? true,
    audioCoachEnabled: (json['audioCoachEnabled'] as bool?) ?? true,
  );
}

class RunSession {
  final String id;
  final DateTime startedAt;
  final int durationSeconds;
  final double distanceMeters;
  final int avgHrBpm;
  final int maxHrBpm;
  final int avgCadenceSpm;
  final double caloriesKcal;
  final Map<int, int> hrZoneSeconds;
  final List<GpsCoordinate> route;
  final bool isSimulated;

  const RunSession({
    required this.id,
    required this.startedAt,
    required this.durationSeconds,
    required this.distanceMeters,
    required this.avgHrBpm,
    required this.maxHrBpm,
    required this.avgCadenceSpm,
    required this.caloriesKcal,
    required this.hrZoneSeconds,
    required this.route,
    this.isSimulated = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'startedAt': startedAt.toIso8601String(),
    'durationSeconds': durationSeconds,
    'distanceMeters': distanceMeters,
    'avgHrBpm': avgHrBpm,
    'maxHrBpm': maxHrBpm,
    'avgCadenceSpm': avgCadenceSpm,
    'caloriesKcal': caloriesKcal,
    'hrZoneSeconds': hrZoneSeconds.map((k, v) => MapEntry(k.toString(), v)),
    'route': route.map((p) => p.toJson()).toList(),
    'isSimulated': isSimulated,
  };

  factory RunSession.fromJson(Map<String, dynamic> json) => RunSession(
    id: json['id'] as String,
    startedAt: DateTime.parse(json['startedAt'] as String),
    durationSeconds: (json['durationSeconds'] as num).toInt(),
    distanceMeters: (json['distanceMeters'] as num).toDouble(),
    avgHrBpm: (json['avgHrBpm'] as num).toInt(),
    maxHrBpm: (json['maxHrBpm'] as num).toInt(),
    avgCadenceSpm: (json['avgCadenceSpm'] as num).toInt(),
    caloriesKcal: (json['caloriesKcal'] as num).toDouble(),
    hrZoneSeconds: ((json['hrZoneSeconds'] as Map<String, dynamic>?) ?? {})
        .map((k, v) => MapEntry(int.parse(k), (v as num).toInt())),
    route: ((json['route'] as List<dynamic>?) ?? [])
        .map((e) => GpsCoordinate.fromJson(e as Map<String, dynamic>))
        .toList(),
    isSimulated: (json['isSimulated'] as bool?) ?? false,
  );
}

/// Offline-First local storage repository (works on iOS, Android & Web).
class LocalStore {
  static const _profileKey = 'runcare_runner_profile_v1';
  static const _runsKey = 'runcare_run_sessions_v1';

  Future<RunnerProfile> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_profileKey);
    if (raw == null) return const RunnerProfile();
    return RunnerProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveProfile(RunnerProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  Future<List<RunSession>> loadRuns() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_runsKey);
    if (raw == null) return const [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => RunSession.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> addRun(RunSession session) async {
    final current = await loadRuns();
    final updated = [session, ...current];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _runsKey,
      jsonEncode(updated.map((r) => r.toJson()).toList()),
    );
  }
}
