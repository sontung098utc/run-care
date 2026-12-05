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
  String get navWatch => 'Aolon 4';

  @override
  String get navProfile => 'Profile';

  @override
  String get onboardingTitle => 'Welcome to RunCare';

  @override
  String get onboardingSubtitle =>
      'Bilingual running & health coach with Aolon Tetra 4 smartwatch integration';

  @override
  String get nameLabel => 'Display Name';

  @override
  String get emailLabel => 'Email (optional for Offline mode)';

  @override
  String get disclaimerAgree =>
      'I understand RunCare provides evidence-based training guidance (ACSM/BJSM) and does not replace medical diagnosis.';

  @override
  String get continueBtn => 'Get Started';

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
  String get weightLabel => 'Weight (kg)';

  @override
  String get heightLabel => 'Height (cm)';

  @override
  String get ageLabel => 'Age';

  @override
  String get restingHrLabel => 'Resting HR (bpm)';

  @override
  String get sexMale => 'Male';

  @override
  String get sexFemale => 'Female';

  @override
  String get saveProfileBtn => 'Save Body Profile';

  @override
  String get profileSavedMsg => 'Body profile saved!';

  @override
  String get distanceLabel => 'Distance';

  @override
  String get paceLabel => 'Pace';

  @override
  String get durationLabel => 'Duration';

  @override
  String get heartRateLabel => 'Heart Rate';

  @override
  String get cadenceLabel => 'Cadence';

  @override
  String get startRunBtn => 'START RUN';

  @override
  String get pauseRunBtn => 'PAUSE';

  @override
  String get resumeRunBtn => 'RESUME';

  @override
  String get finishRunBtn => 'FINISH & SAVE';

  @override
  String get simModeLabel => 'Indoor Simulator (Demo)';

  @override
  String get realGpsLabel => 'Real Outdoor GPS';

  @override
  String get runSummaryTitle => 'Run Summary';

  @override
  String get noRunsYet =>
      'No runs recorded yet. Switch to the Run tab to start!';

  @override
  String get weeklySummaryTitle => 'Overall Stats';

  @override
  String get medicalDisclaimer =>
      'Training guidance based on ACSM/BJSM standards; does not replace medical diagnosis.';
}
