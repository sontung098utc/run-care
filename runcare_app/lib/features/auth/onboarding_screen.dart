import 'package:flutter/material.dart';
import 'package:runcare_app/core/storage/local_store.dart';
import 'package:runcare_app/l10n/app_localizations.dart';

class OnboardingScreen extends StatefulWidget {
  final RunnerProfile initialProfile;
  final Locale locale;
  final VoidCallback onToggleLocale;
  final ValueChanged<RunnerProfile> onComplete;

  const OnboardingScreen({
    super.key,
    required this.initialProfile,
    required this.locale,
    required this.onToggleLocale,
    required this.onComplete,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  bool _accepted = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.initialProfile.displayName);
    _emailCtrl = TextEditingController(text: widget.initialProfile.email);
    _accepted = widget.initialProfile.acceptedDisclaimer;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isVi = widget.locale.languageCode == 'vi';

    return Scaffold(
      appBar: AppBar(
        title: const Text('RunCare'),
        actions: [
          TextButton.icon(
            onPressed: widget.onToggleLocale,
            icon: const Icon(Icons.language),
            label: Text(isVi ? 'VI -> EN' : 'EN -> VI'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Icon(
              Icons.directions_run_rounded,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.onboardingTitle,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.onboardingSubtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _nameCtrl,
              decoration: InputDecoration(
                labelText: l10n.nameLabel,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: l10n.emailLabel,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              color: Colors.amber.withValues(alpha: 0.12),
              child: CheckboxListTile(
                value: _accepted,
                onChanged: (v) => setState(() => _accepted = v ?? false),
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  l10n.disclaimerAgree,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _accepted
                  ? () {
                      final name = _nameCtrl.text.trim().isEmpty
                          ? 'Runner'
                          : _nameCtrl.text.trim();
                      widget.onComplete(
                        widget.initialProfile.copyWith(
                          displayName: name,
                          email: _emailCtrl.text.trim(),
                          acceptedDisclaimer: true,
                        ),
                      );
                    }
                  : null,
              icon: const Icon(Icons.arrow_forward),
              label: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(l10n.continueBtn),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
