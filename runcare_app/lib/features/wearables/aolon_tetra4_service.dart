import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:health/health.dart';

/// Dual-Path Wearable Service specifically engineered for Aolon Tetra 4 on iOS:
/// - Path A (Direct BLE): Scans for Aolon Tetra 4 and decodes standard GATT
///   Heart Rate Service (0x180D) / Measurement Characteristic (0x2A37).
/// - Path B (Apple HealthKit Bridge): Reads heart rate, resting HR, steps, and
///   workouts synced by the Aolon / GloryFitPro companion app into Apple Health.
class AolonTetra4Service {
  static const String heartRateServiceUuid = '180d';
  static const String heartRateCharUuid = '2a37';

  final Health _health = Health();

  /// Decodes a standard Bluetooth GATT Heart Rate Measurement packet (0x2A37).
  /// Bit 0 of flags byte: 0 = UINT8 HR at byte[1], 1 = UINT16 HR at byte[1..2].
  static int? parseBleHeartRateMeasurement(List<int> bytes) {
    if (bytes.length < 2) return null;
    final flags = bytes[0];
    final is16Bit = (flags & 0x01) != 0;
    if (is16Bit) {
      if (bytes.length < 3) return null;
      return bytes[1] | (bytes[2] << 8);
    }
    return bytes[1];
  }

  /// Helper to resolve the best display name for a BLE scan result.
  static String displayNameForScanResult(ScanResult r) {
    final adv = r.advertisementData.advName.trim();
    if (adv.isNotEmpty) return adv;
    final platform = r.device.platformName.trim();
    if (platform.isNotEmpty) return platform;
    return r.device.remoteId.str;
  }

  /// Returns true if a BLE scan result looks like an Aolon/Tetra/Watch/HR wearable.
  static bool isPriorityWearable(ScanResult r) {
    final platform = r.device.platformName.toLowerCase();
    final adv = r.advertisementData.advName.toLowerCase();
    final combined = '$platform $adv';
    return combined.contains('aolon') ||
        combined.contains('tetra') ||
        combined.contains('watch') ||
        combined.contains('hr') ||
        combined.contains('band') ||
        combined.contains('glory') ||
        r.advertisementData.serviceUuids.any(
          (u) => u.toString().toLowerCase().contains(heartRateServiceUuid),
        );
  }

  /// Path A: Scan nearby BLE devices.
  /// When [showAllDevices] is true (default), includes every nearby BLE device
  /// with a non-empty name (advName or platformName) OR any advertised service UUID,
  /// sorted with Aolon/Tetra/Watch/HR devices at the top and strongest RSSI first.
  Future<List<ScanResult>> scanForAolonDevices({
    Duration timeout = const Duration(seconds: 8),
    bool showAllDevices = true,
  }) async {
    final discovered = <String, ScanResult>{};
    final sub = FlutterBluePlus.scanResults.listen((results) {
      for (final r in results) {
        final hasName =
            r.advertisementData.advName.trim().isNotEmpty ||
            r.device.platformName.trim().isNotEmpty;
        final hasServices = r.advertisementData.serviceUuids.isNotEmpty;
        final isPriority = isPriorityWearable(r);

        if (showAllDevices ? (hasName || hasServices) : isPriority) {
          discovered[r.device.remoteId.str] = r;
        }
      }
    });

    await FlutterBluePlus.startScan(timeout: timeout);
    await Future<void>.delayed(timeout);
    await sub.cancel();

    final sorted = discovered.values.toList()
      ..sort((a, b) {
        final aPri = isPriorityWearable(a) ? 0 : 1;
        final bPri = isPriorityWearable(b) ? 0 : 1;
        if (aPri != bPri) return aPri.compareTo(bPri);
        return b.rssi.compareTo(a.rssi);
      });
    return sorted;
  }

  /// Retrieves BLE devices already paired/connected to iOS (e.g. Aolon Tetra 4
  /// connected in iPhone Settings > Bluetooth or via companion app).
  Future<List<BluetoothDevice>> getSystemConnectedDevices() async {
    final byId = <String, BluetoothDevice>{};
    try {
      final sys = await FlutterBluePlus.systemDevices([
        Guid(heartRateServiceUuid),
      ]);
      for (final d in sys) {
        byId[d.remoteId.str] = d;
      }
    } catch (_) {}

    try {
      for (final d in FlutterBluePlus.connectedDevices) {
        byId[d.remoteId.str] = d;
      }
    } catch (_) {}

    return byId.values.toList();
  }

  /// Path A Diagnostic (TC-W01): Inspect all GATT services & characteristics,
  /// and subscribe to standard Heart Rate Measurement (0x2A37) if exposed.
  Future<({
    List<String> serviceUuids,
    Map<String, List<String>> serviceCharacteristics,
    Stream<int>? liveHeartRate,
  })> inspectAndSubscribeHeartRate(BluetoothDevice device) async {
    await device.connect(autoConnect: false);
    final services = await device.discoverServices();
    final uuids = <String>[];
    final serviceChars = <String, List<String>>{};
    Stream<int>? hrStream;

    for (final service in services) {
      final sUuid = service.uuid.toString();
      uuids.add(sUuid);
      serviceChars[sUuid] = service.characteristics
          .map((c) => c.uuid.toString())
          .toList();

      if (hrStream == null &&
          sUuid.toLowerCase().contains(heartRateServiceUuid)) {
        for (final char in service.characteristics) {
          if (char.uuid.toString().toLowerCase().contains(heartRateCharUuid)) {
            await char.setNotifyValue(true);
            hrStream = char.onValueReceived
                .map(parseBleHeartRateMeasurement)
                .where((bpm) => bpm != null && bpm > 25 && bpm < 240)
                .cast<int>();
          }
        }
      }
    }

    return (
      serviceUuids: uuids,
      serviceCharacteristics: serviceChars,
      liveHeartRate: hrStream,
    );
  }

  /// Path B (iOS HealthKit Bridge): Detailed query that distinguishes between
  /// entitlement errors (e.g. Free Apple ID / Sideloadly), permission denial,
  /// empty data, and successful sync.
  Future<({
    bool authorized,
    bool entitlementUnavailable,
    List<HealthDataPoint> samples,
    String? errorMessage,
  })> fetchAppleHealthHeartRateDetailed({
    Duration lookback = const Duration(hours: 24),
  }) async {
    try {
      await _health.configure();
      const types = [
        HealthDataType.HEART_RATE,
        HealthDataType.RESTING_HEART_RATE,
        HealthDataType.DISTANCE_WALKING_RUNNING,
        HealthDataType.STEPS,
      ];
      const permissions = [
        HealthDataAccess.READ,
        HealthDataAccess.READ,
        HealthDataAccess.READ,
        HealthDataAccess.READ,
      ];

      final authorized = await _health.requestAuthorization(
        types,
        permissions: permissions,
      );
      if (!authorized) {
        return (
          authorized: false,
          entitlementUnavailable: false,
          samples: const <HealthDataPoint>[],
          errorMessage: null,
        );
      }

      final now = DateTime.now();
      final start = now.subtract(lookback);
      final samples = await _health.getHealthDataFromTypes(
        types: const [HealthDataType.HEART_RATE],
        startTime: start,
        endTime: now,
      );
      return (
        authorized: true,
        entitlementUnavailable: false,
        samples: samples,
        errorMessage: null,
      );
    } catch (e) {
      final msg = e.toString();
      final lower = msg.toLowerCase();
      final entitlementIssue =
          lower.contains('entitlement') ||
          lower.contains('healthkit') ||
          lower.contains('not available') ||
          lower.contains('missingplugin') ||
          lower.contains('com.apple.developer.healthkit');
      return (
        authorized: false,
        entitlementUnavailable: entitlementIssue,
        samples: const <HealthDataPoint>[],
        errorMessage: msg,
      );
    }
  }

  /// Path B (Guaranteed iOS Fallback): Request Apple HealthKit permission & fetch
  /// heart rate samples synced from Aolon / GloryFitPro companion app.
  Future<List<HealthDataPoint>> fetchRecentAppleHealthHeartRate({
    Duration lookback = const Duration(hours: 24),
  }) async {
    final res = await fetchAppleHealthHeartRateDetailed(lookback: lookback);
    return res.samples;
  }
}
