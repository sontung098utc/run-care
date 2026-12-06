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
  bool _showAllDevices = true;
  List<BluetoothDevice> _systemDevices = const [];
  List<ScanResult> _devices = const [];
  Map<String, List<String>> _discoveredGatt = const {};
  String _statusMsg = '';
  StreamSubscription<int>? _hrSub;

  bool get _isVi => widget.locale.languageCode == 'vi';

  @override
  void initState() {
    super.initState();
    _loadSystemConnectedDevices();
  }

  @override
  void dispose() {
    _hrSub?.cancel();
    super.dispose();
  }

  Future<void> _loadSystemConnectedDevices() async {
    try {
      final sys = await _service.getSystemConnectedDevices();
      if (!mounted) return;
      setState(() => _systemDevices = sys);
    } catch (_) {}
  }

  Future<void> _scanBle() async {
    setState(() {
      _scanning = true;
      _statusMsg = _isVi
          ? 'Đang quét thiết bị Bluetooth xung quanh (8 giây)...'
          : 'Scanning nearby BLE devices (8s)...';
    });
    try {
      final sys = await _service.getSystemConnectedDevices();
      final results = await _service.scanForAolonDevices(
        timeout: const Duration(seconds: 8),
        showAllDevices: _showAllDevices,
      );
      if (!mounted) return;
      setState(() {
        _systemDevices = sys;
        _devices = results;
        _statusMsg = results.isEmpty && sys.isEmpty
            ? (_isVi
                  ? 'Không tìm thấy thiết bị BLE. Hãy bật Bluetooth trên iPhone và đeo đồng hồ gần máy.'
                  : 'No BLE devices found. Ensure iPhone Bluetooth is ON and the watch is nearby.')
            : (_isVi
                  ? 'Tìm thấy ${results.length} thiết bị BLE (${sys.length} đã ghép đôi iPhone). Chạm Kết nối để kiểm tra GATT.'
                  : 'Found ${results.length} BLE device(s) (${sys.length} system-connected). Tap Connect to inspect GATT.');
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _statusMsg = _isVi
            ? 'Không thể quét BLE trên thiết bị này ($e).'
            : 'BLE unavailable on this platform ($e).';
      });
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  Future<void> _connectDevice(
    BluetoothDevice device, {
    String? displayName,
  }) async {
    final name = (displayName != null && displayName.trim().isNotEmpty)
        ? displayName.trim()
        : (device.platformName.trim().isNotEmpty
              ? device.platformName.trim()
              : device.remoteId.str);
    setState(() {
      _statusMsg = _isVi ? 'Đang kết nối tới $name...' : 'Connecting to $name...';
    });
    try {
      final res = await _service.inspectAndSubscribeHeartRate(device);
      await _hrSub?.cancel();
      if (res.liveHeartRate != null) {
        _hrSub = res.liveHeartRate!.listen(widget.onLiveHrUpdate);
      }
      if (!mounted) return;
      setState(() {
        _discoveredGatt = res.serviceCharacteristics;
        _statusMsg = res.liveHeartRate != null
            ? (_isVi
                  ? 'Đã kết nối $name! Đang nhận nhịp tim BLE trực tiếp (0x180D / 0x2A37).'
                  : 'Connected to $name! Live BLE Heart Rate (0x180D / 0x2A37) active.')
            : (_isVi
                  ? 'Đã kết nối $name (${res.serviceUuids.length} services), nhưng firmware không mở chuẩn 0x180D. Xem danh sách UUID bên dưới để phân tích giao thức riêng.'
                  : 'Connected to $name (${res.serviceUuids.length} services), but firmware does not expose standard 0x180D. Inspect discovered UUIDs below.');
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _statusMsg = _isVi ? 'Lỗi kết nối BLE: $e' : 'BLE connect error: $e';
      });
    }
  }

  Future<void> _syncAppleHealth() async {
    setState(() {
      _syncingHealth = true;
      _statusMsg = _isVi
          ? 'Đang đọc nhịp tim từ Apple HealthKit...'
          : 'Reading Heart Rate from Apple HealthKit...';
    });
    try {
      final res = await _service.fetchAppleHealthHeartRateDetailed();
      if (!mounted) return;
      if (res.entitlementUnavailable) {
        setState(() {
          _statusMsg = _isVi
              ? 'Apple HealthKit không khả dụng (thiếu HealthKit entitlement). Lưu ý: Cài bằng Apple ID miễn phí qua Sideloadly sẽ bị Apple lược bỏ quyền HealthKit (cần tài khoản Apple Developer trả phí). Hãy dùng Quét BLE trực tiếp ở trên — BLE hoạt động bình thường với Apple ID miễn phí!'
              : 'Apple HealthKit entitlement unavailable. Note: Free Apple ID sideloading (Sideloadly) strips HealthKit capability (Apple requires a paid Apple Developer account for HealthKit). Use Direct BLE above — Direct BLE works on free Apple IDs!';
        });
      } else if (!res.authorized) {
        setState(() {
          _statusMsg = _isVi
              ? 'Quyền Apple HealthKit bị từ chối hoặc chưa được cấp. Mở Cài đặt > Sức khỏe > Truy cập dữ liệu để bật cho RunCare.'
              : 'Apple HealthKit permission denied. Open iPhone Settings > Health > Data Access to enable RunCare.';
        });
      } else if (res.samples.isNotEmpty) {
        final latest = res.samples.last.value.toJson()['numericValue'];
        final bpm = (latest is num) ? latest.round() : 0;
        if (bpm > 0) {
          widget.onLiveHrUpdate(bpm);
        }
        setState(() {
          _statusMsg = _isVi
              ? 'Đã đồng bộ ${res.samples.length} mẫu nhịp tim từ Apple Health! Mới nhất: $bpm bpm.'
              : 'Synced ${res.samples.length} HR sample(s) from Apple Health! Latest: $bpm bpm.';
        });
      } else {
        setState(() {
          _statusMsg = _isVi
              ? 'Đã cấp quyền HealthKit nhưng không có mẫu nhịp tim nào trong 24h qua. Kiểm tra ứng dụng Aolon/GloryFitPro đã đồng bộ vào Apple Health chưa.'
              : 'HealthKit authorized, but 0 HR samples found in the last 24h. Check that Aolon/GloryFitPro syncs to Apple Health.';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _statusMsg = _isVi
            ? 'Lỗi Apple HealthKit ($e). Lưu ý: Apple ID miễn phí qua Sideloadly không hỗ trợ HealthKit; hãy dùng BLE trực tiếp.'
            : 'Apple HealthKit error ($e). Note: Free Apple ID via Sideloadly strips HealthKit; use Direct BLE instead.';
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
                            : (_isVi
                                  ? 'Chưa kết nối • Quét BLE hoặc đồng bộ HealthKit'
                                  : 'Not connected • Scan BLE or sync HealthKit'),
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
                SwitchListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    _isVi
                        ? 'Hiện tất cả thiết bị Bluetooth'
                        : 'Show All BLE Devices',
                    style: const TextStyle(fontSize: 13),
                  ),
                  value: _showAllDevices,
                  onChanged: _scanning
                      ? null
                      : (v) => setState(() => _showAllDevices = v),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _scanning ? null : _scanBle,
                    icon: _scanning
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.bluetooth_searching),
                    label: Text(l10n.scanAolonBtn),
                  ),
                ),
                if (_systemDevices.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    _isVi
                        ? 'Thiết bị đã ghép đôi trên iPhone (System Connected)'
                        : 'iPhone Paired Devices (System Connected)',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  ..._systemDevices.map((d) {
                    final name = d.platformName.trim().isNotEmpty
                        ? d.platformName.trim()
                        : d.remoteId.str;
                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.bluetooth_connected),
                      title: Text(name),
                      subtitle: Text(d.remoteId.str),
                      trailing: FilledButton.tonal(
                        onPressed: () => _connectDevice(d, displayName: name),
                        child: Text(_isVi ? 'Kết nối' : 'Connect'),
                      ),
                    );
                  }),
                ],
                if (_devices.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    _isVi
                        ? 'Thiết bị BLE quét được (${_devices.length})'
                        : 'Scanned BLE Devices (${_devices.length})',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  ..._devices.map((r) {
                    final displayName =
                        AolonTetra4Service.displayNameForScanResult(r);
                    final isPriority =
                        AolonTetra4Service.isPriorityWearable(r);
                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        isPriority ? Icons.watch_rounded : Icons.bluetooth,
                        color: isPriority
                            ? Theme.of(context).colorScheme.primary
                            : null,
                      ),
                      title: Text(displayName),
                      subtitle: Text(
                        'RSSI: ${r.rssi} dBm • ${r.device.remoteId.str}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: OutlinedButton(
                        onPressed: () => _connectDevice(
                          r.device,
                          displayName: displayName,
                        ),
                        child: Text(_isVi ? 'Kết nối' : 'Connect'),
                      ),
                    );
                  }),
                ],
                if (_discoveredGatt.isNotEmpty) ...[
                  const Divider(),
                  Text(
                    _isVi
                        ? 'GATT Services & Characteristics (${_discoveredGatt.length}):'
                        : 'GATT Services & Characteristics (${_discoveredGatt.length}):',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  ..._discoveredGatt.entries.map(
                    (e) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: SelectableText(
                        '• Service ${e.key}\n  Chars: ${e.value.isEmpty ? "(none)" : e.value.join(", ")}',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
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
                const SizedBox(height: 4),
                Text(
                  _isVi
                      ? 'Lưu ý: HealthKit yêu cầu Apple Developer trả phí (Sideloadly với Apple ID miễn phí sẽ lược bỏ HealthKit; BLE trực tiếp luôn hoạt động).'
                      : 'Note: HealthKit requires a paid Apple Developer account (Free Apple ID via Sideloadly strips HealthKit; Direct BLE works on Free Apple ID).',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 11,
                  ),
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
