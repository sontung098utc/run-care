// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'RunCare - Chạy bộ & Sức khỏe';

  @override
  String get navHome => 'Tổng quan';

  @override
  String get navRun => 'Chạy bộ';

  @override
  String get navAcademy => 'Kỹ thuật';

  @override
  String get navInjury => 'Chấn thương';

  @override
  String get navProfile => 'Hồ sơ';

  @override
  String get watchStatusTitle => 'Đồng hồ Aolon Tetra 4';

  @override
  String get watchBlePath => 'Luồng A: Bluetooth trực tiếp (BLE 0x180D)';

  @override
  String get watchHealthPath => 'Luồng B: Đồng bộ Apple HealthKit';

  @override
  String get scanAolonBtn => 'Quét Aolon Tetra 4 (BLE)';

  @override
  String get syncHealthKitBtn => 'Đọc nhịp tim từ Apple Health';

  @override
  String get biometricsTitle => 'Chỉ số Sinh trắc học';

  @override
  String get hrZonesTitle => '5 Vùng Nhịp tim (Karvonen)';

  @override
  String get medicalDisclaimer =>
      'Thông tin mang tính hỗ trợ tập luyện theo chuẩn ACSM/BJSM, không thay thế chẩn đoán của bác sĩ.';
}
