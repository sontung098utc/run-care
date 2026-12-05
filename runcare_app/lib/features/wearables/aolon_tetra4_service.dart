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

  /// Path A: Scan nearby BLE devices (filtering for Aolon / Tetra or HR devices).
  Future<List<ScanResult>> scanForAolonDevices({
    Duration timeout = const Duration(seconds: 6),
  }) async {
    final discovered = <String, ScanResult>{};
    final sub = FlutterBluePlus.scanResults.listen((results) {
      for (final r in results) {
        final name = r.device.platformName.toLowerCase();
        if (name.contains('aolon') ||
            name.contains('tetra') ||
            name.contains('hr') ||
            r.advertisementData.serviceUuids.any(
              (u) => u.toString().toLowerCase().contains(heartRateServiceUuid),
            )) {
          discovered[r.device.remoteId.str] = r;
        }
      }
    });

    await FlutterBluePlus.startScan(timeout: timeout);
    await Future<void>.delayed(timeout);
    await sub.cancel();
    return discovered.values.toList();
  }

  /// Path A Diagnostic (TC-W01): Inspect GATT services & subscribe to 0x2A37 if exposed.
  Future<({List<String> serviceUuids, Stream<int>? liveHeartRate})>
  inspectAndSubscribeHeartRate(BluetoothDevice device) async {
    await device.connect(autoConnect: false);
    final services = await device.discoverServices();
    final uuids = services.map((s) => s.uuid.toString()).toList();

    for (final service in services) {
      if (service.uuid.toString().toLowerCase().contains(heartRateServiceUuid)) {
        for (final char in service.characteristics) {
          if (char.uuid.toString().toLowerCase().contains(heartRateCharUuid)) {
            await char.setNotifyValue(true);
            final hrStream = char.onValueReceived
                .map(parseBleHeartRateMeasurement)
                .where((bpm) => bpm != null && bpm > 25 && bpm < 240)
                .cast<int>();
            return (serviceUuids: uuids, liveHeartRate: hrStream);
          }
        }
      }
    }
    return (serviceUuids: uuids, liveHeartRate: null);
  }

  /// Path B (Guaranteed iOS Fallback): Request Apple HealthKit permission & fetch
  /// heart rate samples synced from Aolon / GloryFitPro companion app.
  Future<List<HealthDataPoint>> fetchRecentAppleHealthHeartRate({
    Duration lookback = const Duration(hours: 24),
  }) async {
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
    if (!authorized) return const [];

    final now = DateTime.now();
    final start = now.subtract(lookback);
    return _health.getHealthDataFromTypes(
      types: const [HealthDataType.HEART_RATE],
      startTime: start,
      endTime: now,
    );
  }
}
