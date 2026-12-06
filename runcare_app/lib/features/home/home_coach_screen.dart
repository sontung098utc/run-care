import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:runcare_app/core/coaching/coaching_engine.dart';
import 'package:runcare_app/core/location/kalman_filter.dart';
import 'package:runcare_app/core/storage/local_store.dart';
import 'package:runcare_app/core/theme/app_theme.dart';

class HomeCoachScreen extends StatelessWidget {
  final RunnerProfile profile;
  final List<RunSession> runs;
  final Locale locale;
  final int? liveWatchHrBpm;
  final VoidCallback onTapWatchPill;
  final VoidCallback onStartRecommendedRun;

  const HomeCoachScreen({
    super.key,
    required this.profile,
    required this.runs,
    required this.locale,
    this.liveWatchHrBpm,
    required this.onTapWatchPill,
    required this.onStartRecommendedRun,
  });

  bool get _isVi => locale.languageCode == 'vi';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final report = CoachingEngine.analyze(runs: runs, profile: profile);

    final runnerName = profile.displayName.trim().isEmpty
        ? 'Runner'
        : profile.displayName.trim();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          children: [
            _buildHeader(context, runnerName, report, isDark),
            const SizedBox(height: 16),
            _buildWeeklyGoalCard(context, report, isDark),
            const SizedBox(height: 14),
            _buildCoachWorkoutCard(context, report, isDark),
            const SizedBox(height: 14),
            _buildShoeMileageCard(context, report, isDark),
            if (runs.isNotEmpty) ...[
              const SizedBox(height: 18),
              _buildRecentRunsSection(context, isDark),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    String runnerName,
    CoachingReport report,
    bool isDark,
  ) {
    final theme = Theme.of(context);
    final greeting = _isVi ? 'Chào $runnerName,' : 'Hello $runnerName,';
    final subtitle = report.isOverloadRisk
        ? (_isVi
            ? 'Ưu tiên phục hồi nhẹ hôm nay'
            : 'Focus on light recovery today')
        : (_isVi
            ? 'Sẵn sàng cho buổi chạy hôm nay'
            : 'Ready for today\'s run');

    final isWatchConnected = liveWatchHrBpm != null && liveWatchHrBpm! > 0;
    final watchLabel = isWatchConnected
        ? 'Tetra 4 • $liveWatchHrBpm bpm'
        : (_isVi ? 'Tetra 4 • Chưa kết nối' : 'Tetra 4 • Not connected');
    final pillAccent = isWatchConnected
        ? AppTheme.emerald
        : const Color(0xFFF59E0B);
    final pillTextColor = isWatchConnected
        ? (isDark ? AppTheme.emerald : const Color(0xFF15803D))
        : (isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309));

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                style: theme.textTheme.headlineMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Text(subtitle, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Material(
          color: pillAccent.withValues(alpha: isDark ? 0.14 : 0.12),
          shape: StadiumBorder(
            side: BorderSide(
              color: pillAccent.withValues(alpha: 0.4),
              width: 1,
            ),
          ),
          child: InkWell(
            onTap: onTapWatchPill,
            customBorder: const StadiumBorder(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: pillAccent,
                      shape: BoxShape.circle,
                      boxShadow: isWatchConnected
                          ? [
                              BoxShadow(
                                color: pillAccent.withValues(alpha: 0.65),
                                blurRadius: 6,
                              ),
                            ]
                          : null,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    watchLabel,
                    style: TextStyle(
                      color: pillTextColor,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWeeklyGoalCard(
    BuildContext context,
    CoachingReport report,
    bool isDark,
  ) {
    final theme = Theme.of(context);
    final progress = report.weeklyGoalKm > 0
        ? (report.weeklyDistanceKm / report.weeklyGoalKm).clamp(0.0, 1.0)
        : 0.0;
    final completionPct = (progress * 100).round();

    final Color splitBadgeColor;
    final String splitBadgeText;
    if (report.isOverloadRisk) {
      splitBadgeColor = AppTheme.hrRed;
      splitBadgeText = _isVi
          ? 'ACWR ${report.acwr.toStringAsFixed(2)} • Tải cao'
          : 'ACWR ${report.acwr.toStringAsFixed(2)} • Overload';
    } else if (report.easyPercent >= 75) {
      splitBadgeColor = AppTheme.emerald;
      splitBadgeText = _isVi ? '80/20 Chuẩn' : '80/20 Balanced';
    } else {
      splitBadgeColor = AppTheme.coralOrange;
      splitBadgeText = _isVi ? '80/20 Cần giảm tải' : '80/20 Adjust';
    }

    final easyFlex = report.easyPercent.clamp(1, 99);
    final hardFlex = (100 - easyFlex).clamp(1, 99);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _isVi ? 'MỤC TIÊU TUẦN NÀY' : 'WEEKLY GOAL',
                  style: theme.textTheme.labelSmall,
                ),
                _StatusPill(
                  label: splitBadgeText,
                  color: splitBadgeColor,
                  isDark: isDark,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                SizedBox(
                  width: 112,
                  height: 112,
                  child: CustomPaint(
                    painter: _GoalRingPainter(
                      progress: progress,
                      trackColor: isDark
                          ? AppTheme.darkBorder
                          : const Color(0xFFDFE5EE),
                      progressColor: isDark
                          ? AppTheme.voltLime
                          : AppTheme.lightAccent,
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            report.weeklyDistanceKm.toStringAsFixed(1),
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: theme.colorScheme.onSurface,
                              height: 1.1,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '/ ${report.weeklyGoalKm.toStringAsFixed(0)} km',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _StatRow(
                        label: _isVi ? 'Hoàn thành' : 'Completed',
                        value: _isVi
                            ? '$completionPct% (${report.weeklyRunCount} buổi)'
                            : '$completionPct% (${report.weeklyRunCount} runs)',
                      ),
                      const SizedBox(height: 8),
                      _StatRow(
                        label: _isVi ? 'Pace trung bình' : 'Avg Pace',
                        value: '${report.avgPaceFormatted} /km',
                      ),
                      const SizedBox(height: 8),
                      _StatRow(
                        label: _isVi ? 'Tỷ lệ cường độ' : '80/20 Split',
                        value:
                            '${report.easyPercent}% Z1-2 / ${report.hardPercent}% Z3-5',
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: SizedBox(
                          height: 8,
                          child: Row(
                            children: [
                              Expanded(
                                flex: easyFlex,
                                child: Container(color: AppTheme.emerald),
                              ),
                              Expanded(
                                flex: hardFlex,
                                child: Container(color: AppTheme.coralOrange),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCoachWorkoutCard(
    BuildContext context,
    CoachingReport report,
    bool isDark,
  ) {
    final theme = Theme.of(context);
    final zoneColor = switch (report.todayTargetZone) {
      1 => AppTheme.emerald,
      2 => AppTheme.skyBlue,
      3 => AppTheme.coralOrange,
      _ => AppTheme.hrRed,
    };

    final title = _isVi
        ? report.todayWorkoutTitleVi
        : report.todayWorkoutTitleEn;
    final desc = _isVi
        ? report.todayWorkoutDescVi
        : report.todayWorkoutDescEn;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [AppTheme.darkCard, AppTheme.darkCardElevated]
              : const [AppTheme.lightCard, AppTheme.lightCardElevated],
        ),
        border: Border.all(
          color: report.isOverloadRisk
              ? AppTheme.hrRed.withValues(alpha: 0.55)
              : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _isVi ? 'GỢI Ý TỪ COACH HÔM NAY' : "TODAY'S COACH WORKOUT",
                style: theme.textTheme.labelSmall,
              ),
              _StatusPill(
                label: report.isOverloadRisk
                    ? (_isVi
                        ? 'Cảnh báo tải • Z${report.todayTargetZone}'
                        : 'Overload • Z${report.todayTargetZone}')
                    : 'Zone ${report.todayTargetZone}',
                color: report.isOverloadRisk ? AppTheme.hrRed : zoneColor,
                isDark: isDark,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(title, style: theme.textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(desc, style: theme.textTheme.bodySmall),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _MetricChip(
                icon: Icons.timer_outlined,
                iconColor: isDark ? AppTheme.voltLime : AppTheme.lightAccent,
                label: '${report.todayDurationMin} min',
                isDark: isDark,
              ),
              _MetricChip(
                icon: Icons.favorite_rounded,
                iconColor: AppTheme.hrRed,
                label: report.todayHrRange,
                isDark: isDark,
              ),
              _MetricChip(
                icon: Icons.directions_run_rounded,
                iconColor: AppTheme.skyBlue,
                label: report.todayCadenceRange,
                isDark: isDark,
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onStartRecommendedRun,
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.voltLime,
                foregroundColor: AppTheme.darkBg,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                _isVi ? '▶ Bắt đầu bài tập ngay' : '▶ Start Workout Now',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShoeMileageCard(
    BuildContext context,
    CoachingReport report,
    bool isDark,
  ) {
    final theme = Theme.of(context);
    final usedRatio = report.shoeMaxKm > 0
        ? (report.shoeUsedKm / report.shoeMaxKm).clamp(0.0, 1.0)
        : 0.0;
    final usedPct = (usedRatio * 100).round();
    final remainKm = math.max(0.0, report.shoeMaxKm - report.shoeUsedKm);

    final badgeColor = report.shoeNeedsReplacement
        ? AppTheme.hrRed
        : (isDark ? AppTheme.voltLime : AppTheme.lightAccent);
    final badgeText = report.shoeNeedsReplacement
        ? (_isVi ? 'Cần thay giày' : 'Replace Soon')
        : (_isVi ? 'Đệm tốt' : 'Good Cushion');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _isVi ? 'THEO DÕI GIÀY CHẠY' : 'SHOE MILEAGE',
                  style: theme.textTheme.labelSmall,
                ),
                _StatusPill(
                  label: badgeText,
                  color: badgeColor,
                  isDark: isDark,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        report.shoeName,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        report.shoeNeedsReplacement
                            ? (_isVi
                                ? 'Đã vượt 500 km — nên thay để bảo vệ khớp'
                                : 'Over 500 km — replace soon to protect joints')
                            : (_isVi
                                ? 'Còn ${remainKm.toStringAsFixed(0)} km trước khi nên thay'
                                : '${remainKm.toStringAsFixed(0)} km remaining before replacement'),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: theme.colorScheme.onSurface,
                    ),
                    children: [
                      TextSpan(
                        text: report.shoeUsedKm.toStringAsFixed(0),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      TextSpan(
                        text: ' / ${report.shoeMaxKm.toStringAsFixed(0)} km',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: Container(
                height: 8,
                width: double.infinity,
                color: isDark ? AppTheme.darkBorder : const Color(0xFFDFE5EE),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: usedRatio,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      gradient: LinearGradient(
                        colors: report.shoeNeedsReplacement
                            ? const [AppTheme.coralOrange, AppTheme.hrRed]
                            : [
                                AppTheme.skyBlue,
                                isDark
                                    ? AppTheme.voltLime
                                    : AppTheme.lightAccent,
                              ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _isVi
                      ? 'Khuyến nghị thay giày sau 500–650 km'
                      : 'Recommended replacement: 500–650 km',
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                ),
                Text(
                  '$usedPct%',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurface,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentRunsSection(BuildContext context, bool isDark) {
    final theme = Theme.of(context);
    final latestRuns = runs.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _isVi ? 'BUỔI CHẠY GẦN ĐÂY' : 'RECENT RUNS',
                style: theme.textTheme.labelSmall,
              ),
              Text(
                _isVi ? '${runs.length} buổi' : '${runs.length} total',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ...latestRuns.map((run) {
          final km = (run.distanceMeters / 1000.0).toStringAsFixed(2);
          final pace = RunMath.formatPace(
            run.distanceMeters,
            run.durationSeconds,
          );
          final duration = RunMath.formatDuration(run.durationSeconds);
          final dateLabel = _formatDate(run.startedAt);

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: (isDark
                                ? AppTheme.voltLime
                                : AppTheme.lightAccent)
                            .withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.directions_run_rounded,
                        color: isDark
                            ? AppTheme.voltLime
                            : AppTheme.lightAccent,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                '$km km',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '• $pace /km',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              if (run.isSimulated) ...[
                                const SizedBox(width: 6),
                                _StatusPill(
                                  label: 'SIM',
                                  color: AppTheme.skyBlue,
                                  isDark: isDark,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '$dateLabel  •  $duration',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.favorite_rounded,
                          color: AppTheme.hrRed,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${run.avgHrBpm}',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  String _formatDate(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$day/$month • $hour:$minute';
  }
}

class _GoalRingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color progressColor;

  const _GoalRingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 10.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      final progressPaint = Paint()
        ..color = progressColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      final sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        sweepAngle,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GoalRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progressColor != progressColor;
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;

  const _StatRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: theme.textTheme.bodySmall,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: theme.colorScheme.onSurface,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final bool isDark;

  const _StatusPill({
    required this.label,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.16 : 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: color.withValues(alpha: isDark ? 0.35 : 0.25),
          width: 1,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final bool isDark;

  const _MetricChip({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkBg : AppTheme.lightBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
