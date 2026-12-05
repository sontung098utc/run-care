import 'package:flutter/material.dart';
import 'package:runcare_app/core/biometrics/biometrics_calculator.dart';
import 'package:runcare_app/core/storage/local_store.dart';
import 'package:runcare_app/l10n/app_localizations.dart';

class ProfileScreen extends StatefulWidget {
  final RunnerProfile profile;
  final Locale locale;
  final ValueChanged<RunnerProfile> onSaveProfile;

  const ProfileScreen({
    super.key,
    required this.profile,
    required this.locale,
    required this.onSaveProfile,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late double _weightKg;
  late double _heightCm;
  late int _age;
  late int _hrRest;
  late BiologicalSex _sex;

  @override
  void initState() {
    super.initState();
    _syncFromWidget();
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.profile != widget.profile) {
      _syncFromWidget();
    }
  }

  void _syncFromWidget() {
    _weightKg = widget.profile.weightKg;
    _heightCm = widget.profile.heightCm;
    _age = widget.profile.age;
    _hrRest = widget.profile.hrRest;
    _sex = widget.profile.sex;
  }

  static const _zoneColors = [
    Color(0xFF90A4AE),
    Color(0xFF00E676),
    Color(0xFFFFD54F),
    Color(0xFFFF8A65),
    Color(0xFFEF5350),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isVi = widget.locale.languageCode == 'vi';
    final bio = BiometricsCalculator.evaluate(
      weightKg: _weightKg,
      heightCm: _heightCm,
      age: _age,
      sex: _sex,
      hrRest: _hrRest,
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${widget.profile.displayName} • ${l10n.biometricsTitle}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                SegmentedButton<BiologicalSex>(
                  segments: [
                    ButtonSegment(
                      value: BiologicalSex.male,
                      label: Text(l10n.sexMale),
                      icon: const Icon(Icons.male),
                    ),
                    ButtonSegment(
                      value: BiologicalSex.female,
                      label: Text(l10n.sexFemale),
                      icon: const Icon(Icons.female),
                    ),
                  ],
                  selected: {_sex},
                  onSelectionChanged: (s) => setState(() => _sex = s.first),
                ),
                const SizedBox(height: 12),
                _sliderRow(
                  label: '${l10n.weightLabel}: ${_weightKg.toStringAsFixed(1)}',
                  value: _weightKg,
                  min: 35,
                  max: 130,
                  onChanged: (v) =>
                      setState(() => _weightKg = (v * 2).round() / 2.0),
                ),
                _sliderRow(
                  label: '${l10n.heightLabel}: ${_heightCm.toInt()}',
                  value: _heightCm,
                  min: 140,
                  max: 210,
                  onChanged: (v) =>
                      setState(() => _heightCm = v.roundToDouble()),
                ),
                _sliderRow(
                  label: '${l10n.ageLabel}: $_age',
                  value: _age.toDouble(),
                  min: 14,
                  max: 80,
                  onChanged: (v) => setState(() => _age = v.round()),
                ),
                _sliderRow(
                  label: '${l10n.restingHrLabel}: $_hrRest',
                  value: _hrRest.toDouble(),
                  min: 40,
                  max: 100,
                  onChanged: (v) => setState(() => _hrRest = v.round()),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      widget.onSaveProfile(
                        widget.profile.copyWith(
                          weightKg: _weightKg,
                          heightCm: _heightCm,
                          age: _age,
                          sex: _sex,
                          hrRest: _hrRest,
                        ),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.profileSavedMsg)),
                      );
                    },
                    icon: const Icon(Icons.save_outlined),
                    label: Text(l10n.saveProfileBtn),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _metricCard(
                'BMI',
                bio.bmi.toString(),
                isVi ? bio.bmiCategoryVi : bio.bmiCategoryEn,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _metricCard('BMR', '${bio.bmrKcal.toInt()}', 'kcal/day'),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _metricCard('HRmax', '${bio.hrMaxTanaka}', 'Tanaka bpm'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.hrZonesTitle,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                ...List.generate(bio.zones.length, (i) {
                  final z = bio.zones[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 24,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _zoneColors[i],
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Z${z.zone}',
                            style: const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(isVi ? z.nameVi : z.nameEn)),
                        Text(
                          '${z.minBpm}–${z.maxBpm} bpm',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _sliderRow({
    required String label,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        Slider(value: value, min: min, max: max, onChanged: onChanged),
      ],
    );
  }

  Widget _metricCard(String title, String value, String sub) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(title, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF00E676),
              ),
            ),
            Text(
              sub,
              style: const TextStyle(fontSize: 11),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
