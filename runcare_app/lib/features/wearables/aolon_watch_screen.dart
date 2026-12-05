import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:runcare_app/features/wearables/aolon_tetra4_service.dart';
import 'package:runcare_app/l10n/app_localizations.dart';

class AolonWatchScreen extends StatefulWidget {
  final Locale locale;
  final int? liveHrBpm;
  final ValueChanged<int> onLiveHrUpdate;

  const AolonWatchScreen({
    super.key,
    required this.locale,
    this.liveHrBpm,
    required this.onLiveHrUpdate,
  });

  @override
  State<AolonWatchScreen> createState() => _AolonWatchScreenState();
}

class _AolonWatchScreenState extends State<AolonWatchScreen> {
  final _service = AolonTetra4Service();
  bool _scanning = false;
  bool _syncingHealth = false;
  List<ScanResult> _devices = const [];
  List<String> _discoveredUuids = const [];
  String _statusMsg = '';
  StreamSubscription<int>? _hrSub;

  @override
  void dispose() {
    _hrSub?.cancel();
    super.dispose();
  }

  Future<void> _scanBle() async {
    setState(() {
      _scanning = true;
      _statusMsg = 'Scanning BLE for Aolon Tetra 4...';
    });
    try {
      final results = await _service.scanForAolonDevices();
      setState(() {
        _devices = results;
        _statusMsg = results.isEmpty
            ? 'No BLE devices found (On iPhone, ensure Bluetooth is ON or use Apple HealthKit below).'
            : 'Found ${results.length} device(s). Tap to inspect GATT 0x180D.';
      });
    } catch (e) {
      setState(() {
        _statusMsg = 'BLE unavailable on this platform ($e).';
      });
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  Future<void> _connectDevice(BluetoothDevice device) async {
    setState(() => _statusMsg = 'Connecting to ${device.platformName}...');
    try {
      final res = await _service.inspectAndSubscribeHeartRate(device);
      await _hrSub?.cancel();
      if (res.liveHeartRate != null) {
        _hrSub = res.liveHeartRate!.listen(widget.onLiveHrUpdate);
      }
      setState(() {
        _discoveredUuids = res.serviceUuids;
        _statusMsg = res.liveHeartRate != null
            ? 'Connected! Live BLE Heart Rate (0x180D) active.'
            : 'Connected, but firmware does not expose open 0x180D -> Use Path B (Apple HealthKit).';
      });
    } catch (e) {
      setState(() => _statusMsg = 'BLE connect error: $e');
    }
  }

  Future<void> _syncAppleHealth() async {
    setState(() {
      _syncingHealth = true;
      _statusMsg = 'Reading Heart Rate from Apple HealthKit...';
    });
    try {
      final points = await _service.fetchRecentAppleHealthHeartRate();
      if (points.isNotEmpty) {
        final latest = points.last.value.toJson()['numericValue'];
        final bpm = (latest is num) ? latest.round() : 72;
        widget.onLiveHrUpdate(bpm);
        setState(() {
          _statusMsg =
              'Synced ${points.length} HR sample(s) from Apple Health! Latest: $bpm bpm.';
        });
      } else {
        setState(() {
          _statusMsg =
              'No recent HR samples found. Ensure Aolon/GloryFitPro is enabled in Apple Health -> Apps.';
        });
      }
    } catch (e) {
      setState(() {
        _statusMsg =
            'Apple HealthKit requires physical iPhone build (.ipa). ($e)';
      });
    } finally {
      if (mounted) setState(() => _syncingHealth = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  Icons.watch_rounded,
                  size: 40,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.watchStatusTitle,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        widget.liveHrBpm != null
                            ? '${l10n.heartRateLabel}: ${widget.liveHrBpm} bpm'
                            : 'Dual-Path iOS Ready (BLE + HealthKit)',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.watchBlePath,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _scanning ? null : _scanBle,
                    icon: const Icon(Icons.bluetooth_searching),
                    label: Text(l10n.scanAolonBtn),
                  ),
                ),
                if (_devices.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  ..._devices.map(
                    (r) => ListTile(
                      dense: true,
                      leading: const Icon(Icons.bluetooth),
                      title: Text(
                        r.device.platformName.isEmpty
                            ? r.device.remoteId.str
                            : r.device.platformName,
                      ),
                      subtitle: Text('RSSI: ${r.rssi} dBm'),
                      onTap: () => _connectDevice(r.device),
                    ),
                  ),
                ],
                if (_discoveredUuids.isNotEmpty) ...[
                  const Divider(),
                  Text(
                    'GATT UUIDs: ${_discoveredUuids.join(", ")}',
                    style: const TextStyle(fontSize: 11),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.watchHealthPath,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _syncingHealth ? null : _syncAppleHealth,
                    icon: const Icon(Icons.favorite, color: Colors.redAccent),
                    label: Text(l10n.syncHealthKitBtn),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_statusMsg.isNotEmpty) ...[
          const SizedBox(height: 12),
          Card(
            color: Colors.blueGrey.withValues(alpha: 0.2),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(_statusMsg, style: const TextStyle(fontSize: 12)),
            ),
          ),
        ],
      ],
    );
  }
}
