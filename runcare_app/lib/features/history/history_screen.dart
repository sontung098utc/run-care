import 'package:flutter/material.dart';
import 'package:runcare_app/core/location/kalman_filter.dart';
import 'package:runcare_app/core/storage/local_store.dart';
import 'package:runcare_app/l10n/app_localizations.dart';

class HistoryScreen extends StatelessWidget {
  final List<RunSession> runs;
  final Locale locale;

  const HistoryScreen({super.key, required this.runs, required this.locale});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final totalKm =
        runs.fold<double>(0.0, (sum, r) => sum + r.distanceMeters) / 1000.0;
    final totalSec = runs.fold<int>(0, (sum, r) => sum + r.durationSeconds);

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
                  l10n.weeklySummaryTitle,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _kpi('${runs.length}', 'Runs'),
                    _kpi('${totalKm.toStringAsFixed(2)} km', l10n.distanceLabel),
                    _kpi(RunMath.formatDuration(totalSec), l10n.durationLabel),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (runs.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(l10n.noRunsYet, textAlign: TextAlign.center),
            ),
          )
        else
          ...runs.map(
            (r) => Card(
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF00E676),
                  foregroundColor: Colors.black,
                  child: Icon(Icons.directions_run),
                ),
                title: Text(
                  '${(r.distanceMeters / 1000).toStringAsFixed(2)} km • ${RunMath.formatPace(r.distanceMeters, r.durationSeconds)} /km',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '${RunMath.formatDuration(r.durationSeconds)} • HR ${r.avgHrBpm} bpm • ${r.caloriesKcal.toInt()} kcal${r.isSimulated ? " (Demo)" : ""}',
                ),
                trailing: Text(
                  '${r.startedAt.day}/${r.startedAt.month}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _kpi(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF00E676),
          ),
        ),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}
