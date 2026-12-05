import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:runcare_app/core/storage/local_store.dart';
import 'package:runcare_app/core/theme/app_theme.dart';
import 'package:runcare_app/features/academy/academy_screen.dart';
import 'package:runcare_app/features/auth/onboarding_screen.dart';
import 'package:runcare_app/features/home/home_coach_screen.dart';
import 'package:runcare_app/features/injuries/injury_hub_screen.dart';
import 'package:runcare_app/features/profile/profile_screen.dart';
import 'package:runcare_app/features/run_tracker/run_tracker_screen.dart';
import 'package:runcare_app/features/wearables/aolon_watch_screen.dart';
import 'package:runcare_app/l10n/app_localizations.dart';

void main() {
  runApp(const RunCareApp());
}

class RunCareApp extends StatefulWidget {
  const RunCareApp({super.key});

  @override
  State<RunCareApp> createState() => _RunCareAppState();
}

class _RunCareAppState extends State<RunCareApp> {
  final _store = LocalStore();
  Locale _locale = const Locale('vi');
  ThemeMode _themeMode = ThemeMode.dark;
  RunnerProfile _profile = const RunnerProfile();
  List<RunSession> _runs = const [];
  int? _liveWatchHr;
  int _tabIndex = 0; // Default to Home / Coach tab after onboarding
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final profile = await _store.loadProfile();
    final runs = await _store.loadRuns();
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _runs = runs;
      _loaded = true;
    });
  }

  void _toggleLocale() {
    setState(() {
      _locale = _locale.languageCode == 'vi'
          ? const Locale('en')
          : const Locale('vi');
    });
  }

  void _toggleThemeMode() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark
          ? ThemeMode.light
          : ThemeMode.dark;
    });
  }

  Future<void> _updateProfile(RunnerProfile updated) async {
    setState(() => _profile = updated);
    await _store.saveProfile(updated);
  }

  Future<void> _addRun(RunSession session) async {
    setState(() => _runs = [session, ..._runs]);
    await _store.addRun(session);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: _locale,
      supportedLocales: const [Locale('vi'), Locale('en')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      home: !_loaded
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : !_profile.acceptedDisclaimer
          ? OnboardingScreen(
              initialProfile: _profile,
              locale: _locale,
              onToggleLocale: _toggleLocale,
              onComplete: _updateProfile,
            )
          : _MainHomeShell(
              locale: _locale,
              themeMode: _themeMode,
              tabIndex: _tabIndex,
              profile: _profile,
              runs: _runs,
              liveWatchHr: _liveWatchHr,
              onSelectTab: (i) => setState(() => _tabIndex = i),
              onToggleLocale: _toggleLocale,
              onToggleThemeMode: _toggleThemeMode,
              onSaveProfile: _updateProfile,
              onSaveRun: _addRun,
              onLiveHrUpdate: (bpm) => setState(() => _liveWatchHr = bpm),
            ),
    );
  }
}

class _MainHomeShell extends StatelessWidget {
  final Locale locale;
  final ThemeMode themeMode;
  final int tabIndex;
  final RunnerProfile profile;
  final List<RunSession> runs;
  final int? liveWatchHr;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onToggleLocale;
  final VoidCallback onToggleThemeMode;
  final ValueChanged<RunnerProfile> onSaveProfile;
  final ValueChanged<RunSession> onSaveRun;
  final ValueChanged<int> onLiveHrUpdate;

  const _MainHomeShell({
    required this.locale,
    required this.themeMode,
    required this.tabIndex,
    required this.profile,
    required this.runs,
    required this.liveWatchHr,
    required this.onSelectTab,
    required this.onToggleLocale,
    required this.onToggleThemeMode,
    required this.onSaveProfile,
    required this.onSaveRun,
    required this.onLiveHrUpdate,
  });

  void _openWatchSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => SizedBox(
        height: MediaQuery.of(ctx).size.height * 0.78,
        child: AolonWatchScreen(
          locale: locale,
          liveHrBpm: liveWatchHr,
          onLiveHrUpdate: onLiveHrUpdate,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isVi = locale.languageCode == 'vi';
    final isDark = themeMode == ThemeMode.dark;

    final pages = [
      HomeCoachScreen(
        profile: profile,
        runs: runs,
        locale: locale,
        liveWatchHrBpm: liveWatchHr,
        onTapWatchPill: () => _openWatchSheet(context),
        onStartRecommendedRun: () => onSelectTab(1),
      ),
      RunTrackerScreen(
        profile: profile,
        locale: locale,
        liveWatchHrBpm: liveWatchHr,
        onSaveRun: onSaveRun,
      ),
      AcademyScreen(locale: locale),
      InjuryHubScreen(locale: locale),
      ProfileScreen(
        profile: profile,
        locale: locale,
        onSaveProfile: onSaveProfile,
        onOpenWatchSetup: () => _openWatchSheet(context),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            onPressed: onToggleThemeMode,
            tooltip: isDark
                ? (isVi ? 'Chuyển giao diện sáng' : 'Switch to Light Mode')
                : (isVi ? 'Chuyển giao diện tối' : 'Switch to Dark Mode'),
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
          ),
          TextButton.icon(
            onPressed: onToggleLocale,
            icon: const Icon(Icons.language),
            label: Text(isVi ? 'VI -> EN' : 'EN -> VI'),
          ),
        ],
      ),
      body: IndexedStack(index: tabIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tabIndex,
        onDestinationSelected: onSelectTab,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: l10n.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.directions_run_outlined),
            selectedIcon: const Icon(Icons.directions_run_rounded),
            label: l10n.navRun,
          ),
          NavigationDestination(
            icon: const Icon(Icons.school_outlined),
            selectedIcon: const Icon(Icons.school_rounded),
            label: l10n.navAcademy,
          ),
          NavigationDestination(
            icon: const Icon(Icons.healing_outlined),
            selectedIcon: const Icon(Icons.healing_rounded),
            label: l10n.navInjury,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person_rounded),
            label: l10n.navProfile,
          ),
        ],
      ),
    );
  }
}
