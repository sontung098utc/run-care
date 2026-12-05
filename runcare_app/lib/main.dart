import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:runcare_app/core/biometrics/biometrics_calculator.dart';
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
  Locale _locale = const Locale('vi');

  void _toggleLocale() {
    setState(() {
      _locale = _locale.languageCode == 'vi'
          ? const Locale('en')
          : const Locale('vi');
    });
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
      home: Sprint1ShellScreen(
        locale: _locale,
        onToggleLocale: _toggleLocale,
      ),
    );
  }
}

class Sprint1ShellScreen extends StatelessWidget {
  final Locale locale;
  final VoidCallback onToggleLocale;

  const Sprint1ShellScreen({
    super.key,
    required this.locale,
    required this.onToggleLocale,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sample = BiometricsCalculator.evaluate(
      weightKg: 68,
      heightCm: 172,
      age: 30,
      sex: BiologicalSex.male,
      hrRest: 60,
    );
    final isVi = locale.languageCode == 'vi';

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
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.watchStatusTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text('• ${l10n.watchBlePath}'),
                  Text('• ${l10n.watchHealthPath}'),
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
                    l10n.biometricsTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'BMI: ${sample.bmi} (${isVi ? sample.bmiCategoryVi : sample.bmiCategoryEn}) • BMR: ${sample.bmrKcal.toInt()} kcal • HRmax: ${sample.hrMaxTanaka} bpm',
                  ),
                  const Divider(height: 24),
                  Text(
                    l10n.hrZonesTitle,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  ...sample.zones.map(
                    (z) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text(
                        'Z${z.zone} ${isVi ? z.nameVi : z.nameEn}: ${z.minBpm}–${z.maxBpm} bpm',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.medicalDisclaimer,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
