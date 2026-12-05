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
  String get navWatch => 'Aolon 4';

  @override
  String get navProfile => 'Hồ sơ';

  @override
  String get onboardingTitle => 'Chào mừng đến với RunCare';

  @override
  String get onboardingSubtitle =>
      'Trợ lý chạy bộ & theo dõi sức khỏe song ngữ tích hợp đồng hồ Aolon Tetra 4';

  @override
  String get nameLabel => 'Tên hiển thị';

  @override
  String get emailLabel => 'Email (tuỳ chọn cho chế độ Offline)';

  @override
  String get disclaimerAgree =>
      'Tôi hiểu RunCare hỗ trợ tập luyện theo chuẩn khoa học (ACSM/BJSM) và không thay thế chẩn đoán y khoa của bác sĩ.';

  @override
  String get continueBtn => 'Bắt đầu sử dụng';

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
  String get weightLabel => 'Cân nặng (kg)';

  @override
  String get heightLabel => 'Chiều cao (cm)';

  @override
  String get ageLabel => 'Độ tuổi';

  @override
  String get restingHrLabel => 'Nhịp tim nghỉ (bpm)';

  @override
  String get sexMale => 'Nam';

  @override
  String get sexFemale => 'Nữ';

  @override
  String get saveProfileBtn => 'Lưu hồ sơ cơ thể';

  @override
  String get profileSavedMsg => 'Đã lưu hồ sơ cơ thể!';

  @override
  String get distanceLabel => 'Quãng đường';

  @override
  String get paceLabel => 'Tốc độ (Pace)';

  @override
  String get durationLabel => 'Thời gian';

  @override
  String get heartRateLabel => 'Nhịp tim';

  @override
  String get cadenceLabel => 'Guồng chân';

  @override
  String get startRunBtn => 'BẮT ĐẦU CHẠY';

  @override
  String get pauseRunBtn => 'TẠM DỪNG';

  @override
  String get resumeRunBtn => 'TIẾP TỤC';

  @override
  String get finishRunBtn => 'KẾT THÚC & LƯU';

  @override
  String get simModeLabel => 'Mô phỏng chạy (Test trong nhà)';

  @override
  String get realGpsLabel => 'GPS thực tế ngoài trời';

  @override
  String get runSummaryTitle => 'Tổng kết Buổi chạy';

  @override
  String get noRunsYet =>
      'Chưa có buổi chạy nào. Hãy chuyển sang tab Chạy bộ để bắt đầu!';

  @override
  String get weeklySummaryTitle => 'Thống kê Tổng hợp';

  @override
  String get medicalDisclaimer =>
      'Thông tin mang tính hỗ trợ tập luyện theo chuẩn ACSM/BJSM, không thay thế chẩn đoán của bác sĩ.';
}
