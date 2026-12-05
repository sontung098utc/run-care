import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:runcare_app/core/storage/local_store.dart';
import 'package:runcare_app/features/auth/onboarding_screen.dart';
import 'package:runcare_app/features/history/history_screen.dart';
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
  RunnerProfile _profile = const RunnerProfile();
  List<RunSession> _runs = const [];
  int? _liveWatchHr;
  int _tabIndex = 1; // Default to Run tab after onboarding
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
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00E676),
          brightness: Brightness.dark,
        ),
      ),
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
              tabIndex: _tabIndex,
              profile: _profile,
              runs: _runs,
              liveWatchHr: _liveWatchHr,
              onSelectTab: (i) => setState(() => _tabIndex = i),
              onToggleLocale: _toggleLocale,
              onSaveProfile: _updateProfile,
              onSaveRun: _addRun,
              onLiveHrUpdate: (bpm) => setState(() => _liveWatchHr = bpm),
            ),
    );
  }
}

class _MainHomeShell extends StatelessWidget {
  final Locale locale;
  final int tabIndex;
  final RunnerProfile profile;
  final List<RunSession> runs;
  final int? liveWatchHr;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onToggleLocale;
  final ValueChanged<RunnerProfile> onSaveProfile;
  final ValueChanged<RunSession> onSaveRun;
  final ValueChanged<int> onLiveHrUpdate;

  const _MainHomeShell({
    required this.locale,
    required this.tabIndex,
    required this.profile,
    required this.runs,
    required this.liveWatchHr,
    required this.onSelectTab,
    required this.onToggleLocale,
    required this.onSaveProfile,
    required this.onSaveRun,
    required this.onLiveHrUpdate,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isVi = locale.languageCode == 'vi';

    final pages = [
      HistoryScreen(runs: runs, locale: locale),
      RunTrackerScreen(
        profile: profile,
        locale: locale,
        liveWatchHrBpm: liveWatchHr,
        onSaveRun: onSaveRun,
      ),
      AolonWatchScreen(
        locale: locale,
        liveHrBpm: liveWatchHr,
        onLiveHrUpdate: onLiveHrUpdate,
      ),
      ProfileScreen(
        profile: profile,
        locale: locale,
        onSaveProfile: onSaveProfile,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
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
            icon: const Icon(Icons.history),
            label: l10n.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.directions_run),
            label: l10n.navRun,
          ),
          NavigationDestination(
            icon: const Icon(Icons.watch),
            label: l10n.navWatch,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person),
            label: l10n.navProfile,
          ),
        ],
      ),
    );
  }
}
