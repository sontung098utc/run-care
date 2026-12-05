// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'RunCare - Running & Health';

  @override
  String get navHome => 'Home';

  @override
  String get navRun => 'Run';

  @override
  String get navAcademy => 'Academy';

  @override
  String get navInjury => 'Injuries';

  @override
  String get navProfile => 'Profile';

  @override
  String get watchStatusTitle => 'Aolon Tetra 4 Watch';

  @override
  String get watchBlePath => 'Path A: Direct Bluetooth (BLE 0x180D)';

  @override
  String get watchHealthPath => 'Path B: Apple HealthKit Bridge';

  @override
  String get scanAolonBtn => 'Scan Aolon Tetra 4 (BLE)';

  @override
  String get syncHealthKitBtn => 'Read Heart Rate from Apple Health';

  @override
  String get biometricsTitle => 'Biometric Profile';

  @override
  String get hrZonesTitle => '5 Heart Rate Zones (Karvonen)';

  @override
  String get medicalDisclaimer =>
      'Training guidance based on ACSM/BJSM standards; does not replace medical diagnosis.';
}
