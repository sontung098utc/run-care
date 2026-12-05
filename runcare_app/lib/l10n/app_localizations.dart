import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In vi, this message translates to:
  /// **'RunCare - Chạy bộ & Sức khỏe'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In vi, this message translates to:
  /// **'Tổng quan'**
  String get navHome;

  /// No description provided for @navRun.
  ///
  /// In vi, this message translates to:
  /// **'Chạy bộ'**
  String get navRun;

  /// No description provided for @navAcademy.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật'**
  String get navAcademy;

  /// No description provided for @navInjury.
  ///
  /// In vi, this message translates to:
  /// **'Chấn thương'**
  String get navInjury;

  /// No description provided for @navWatch.
  ///
  /// In vi, this message translates to:
  /// **'Aolon 4'**
  String get navWatch;

  /// No description provided for @navProfile.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ'**
  String get navProfile;

  /// No description provided for @onboardingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chào mừng đến với RunCare'**
  String get onboardingTitle;

  /// No description provided for @onboardingSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Trợ lý chạy bộ & theo dõi sức khỏe song ngữ tích hợp đồng hồ Aolon Tetra 4'**
  String get onboardingSubtitle;

  /// No description provided for @nameLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tên hiển thị'**
  String get nameLabel;

  /// No description provided for @emailLabel.
  ///
  /// In vi, this message translates to:
  /// **'Email (tuỳ chọn cho chế độ Offline)'**
  String get emailLabel;

  /// No description provided for @disclaimerAgree.
  ///
  /// In vi, this message translates to:
  /// **'Tôi hiểu RunCare hỗ trợ tập luyện theo chuẩn khoa học (ACSM/BJSM) và không thay thế chẩn đoán y khoa của bác sĩ.'**
  String get disclaimerAgree;

  /// No description provided for @continueBtn.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu sử dụng'**
  String get continueBtn;

  /// No description provided for @watchStatusTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đồng hồ Aolon Tetra 4'**
  String get watchStatusTitle;

  /// No description provided for @watchBlePath.
  ///
  /// In vi, this message translates to:
  /// **'Luồng A: Bluetooth trực tiếp (BLE 0x180D)'**
  String get watchBlePath;

  /// No description provided for @watchHealthPath.
  ///
  /// In vi, this message translates to:
  /// **'Luồng B: Đồng bộ Apple HealthKit'**
  String get watchHealthPath;

  /// No description provided for @scanAolonBtn.
  ///
  /// In vi, this message translates to:
  /// **'Quét Aolon Tetra 4 (BLE)'**
  String get scanAolonBtn;

  /// No description provided for @syncHealthKitBtn.
  ///
  /// In vi, this message translates to:
  /// **'Đọc nhịp tim từ Apple Health'**
  String get syncHealthKitBtn;

  /// No description provided for @biometricsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ số Sinh trắc học'**
  String get biometricsTitle;

  /// No description provided for @hrZonesTitle.
  ///
  /// In vi, this message translates to:
  /// **'5 Vùng Nhịp tim (Karvonen)'**
  String get hrZonesTitle;

  /// No description provided for @weightLabel.
  ///
  /// In vi, this message translates to:
  /// **'Cân nặng (kg)'**
  String get weightLabel;

  /// No description provided for @heightLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chiều cao (cm)'**
  String get heightLabel;

  /// No description provided for @ageLabel.
  ///
  /// In vi, this message translates to:
  /// **'Độ tuổi'**
  String get ageLabel;

  /// No description provided for @restingHrLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nhịp tim nghỉ (bpm)'**
  String get restingHrLabel;

  /// No description provided for @sexMale.
  ///
  /// In vi, this message translates to:
  /// **'Nam'**
  String get sexMale;

  /// No description provided for @sexFemale.
  ///
  /// In vi, this message translates to:
  /// **'Nữ'**
  String get sexFemale;

  /// No description provided for @saveProfileBtn.
  ///
  /// In vi, this message translates to:
  /// **'Lưu hồ sơ cơ thể'**
  String get saveProfileBtn;

  /// No description provided for @profileSavedMsg.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu hồ sơ cơ thể!'**
  String get profileSavedMsg;

  /// No description provided for @distanceLabel.
  ///
  /// In vi, this message translates to:
  /// **'Quãng đường'**
  String get distanceLabel;

  /// No description provided for @paceLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tốc độ (Pace)'**
  String get paceLabel;

  /// No description provided for @durationLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian'**
  String get durationLabel;

  /// No description provided for @heartRateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nhịp tim'**
  String get heartRateLabel;

  /// No description provided for @cadenceLabel.
  ///
  /// In vi, this message translates to:
  /// **'Guồng chân'**
  String get cadenceLabel;

  /// No description provided for @startRunBtn.
  ///
  /// In vi, this message translates to:
  /// **'BẮT ĐẦU CHẠY'**
  String get startRunBtn;

  /// No description provided for @pauseRunBtn.
  ///
  /// In vi, this message translates to:
  /// **'TẠM DỪNG'**
  String get pauseRunBtn;

  /// No description provided for @resumeRunBtn.
  ///
  /// In vi, this message translates to:
  /// **'TIẾP TỤC'**
  String get resumeRunBtn;

  /// No description provided for @finishRunBtn.
  ///
  /// In vi, this message translates to:
  /// **'KẾT THÚC & LƯU'**
  String get finishRunBtn;

  /// No description provided for @simModeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mô phỏng chạy (Test trong nhà)'**
  String get simModeLabel;

  /// No description provided for @realGpsLabel.
  ///
  /// In vi, this message translates to:
  /// **'GPS thực tế ngoài trời'**
  String get realGpsLabel;

  /// No description provided for @runSummaryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tổng kết Buổi chạy'**
  String get runSummaryTitle;

  /// No description provided for @noRunsYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có buổi chạy nào. Hãy chuyển sang tab Chạy bộ để bắt đầu!'**
  String get noRunsYet;

  /// No description provided for @weeklySummaryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thống kê Tổng hợp'**
  String get weeklySummaryTitle;

  /// No description provided for @medicalDisclaimer.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin mang tính hỗ trợ tập luyện theo chuẩn ACSM/BJSM, không thay thế chẩn đoán của bác sĩ.'**
  String get medicalDisclaimer;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
