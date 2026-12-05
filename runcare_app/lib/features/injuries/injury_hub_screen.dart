import 'package:flutter/material.dart';
import 'package:runcare_app/features/injuries/injury_data.dart';

class InjuryHubScreen extends StatefulWidget {
  final Locale locale;

  const InjuryHubScreen({super.key, required this.locale});

  @override
  State<InjuryHubScreen> createState() => _InjuryHubScreenState();
}

class _InjuryHubScreenState extends State<InjuryHubScreen>
    with SingleTickerProviderStateMixin {
  static const Color _voltLime = Color(0xFFC8FF00);
  static const Color _hotspotAlert = Color(0xFFFF6B4A);
  static const Color _redFlagColor = Color(0xFFFF4D4F);

  late String _selectedInjuryId;
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _selectedInjuryId = kRunningInjuries.first.id;
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  RunningInjury get _selectedInjury => kRunningInjuries.firstWhere(
    (item) => item.id == _selectedInjuryId,
    orElse: () => kRunningInjuries.first,
  );

  @override
  Widget build(BuildContext context) {
    final isVi = widget.locale.languageCode == 'vi';
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final injury = _selectedInjury;

    final surfaceCard = isDark
        ? const Color(0xFF14181F)
        : theme.colorScheme.surfaceContainerLow;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.08);
    final accentTextColor = isDark ? _voltLime : const Color(0xFF4A6600);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        _buildBodyMapCard(
          context: context,
          isVi: isVi,
          isDark: isDark,
          surfaceCard: surfaceCard,
          borderColor: borderColor,
          accentTextColor: accentTextColor,
        ),
        const SizedBox(height: 16),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          child: _buildInjuryDetailCard(
            key: ValueKey(injury.id),
            context: context,
            injury: injury,
            isVi: isVi,
            isDark: isDark,
            surfaceCard: surfaceCard,
            borderColor: borderColor,
            accentTextColor: accentTextColor,
          ),
        ),
        const SizedBox(height: 16),
        _buildMedicalDisclaimerFooter(
          context: context,
          isVi: isVi,
          isDark: isDark,
          borderColor: borderColor,
        ),
      ],
    );
  }

  Widget _buildBodyMapCard({
    required BuildContext context,
    required bool isVi,
    required bool isDark,
    required Color surfaceCard,
    required Color borderColor,
    required Color accentTextColor,
  }) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _voltLime.withValues(alpha: isDark ? 0.16 : 0.35),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.accessibility_new_rounded,
                  color: accentTextColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isVi
                          ? 'Bản đồ Chấn thương & Phục hồi'
                          : 'Injury Prevention & Rehab Map',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isVi
                          ? 'Chạm vào điểm phát sáng trên chi dưới hoặc chọn nhanh bên dưới'
                          : 'Tap a glowing lower-body hotspot or pick a region below',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: AspectRatio(
                aspectRatio: 1.0,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final mapWidth = constraints.maxWidth;
                    final mapHeight = constraints.maxHeight;

                    return Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: isDark
                              ? const [Color(0xFF0E131A), Color(0xFF171E28)]
                              : const [Color(0xFFF3F6FA), Color(0xFFE9EEF4)],
                        ),
                        border: Border.all(color: borderColor),
                      ),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _LowerBodyMapPainter(
                                isDark: isDark,
                                accentColor: _voltLime,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 10,
                            left: mapWidth * 0.14,
                            child: _viewBadge(
                              isVi ? 'MẶT TRƯỚC' : 'FRONT',
                              isDark,
                            ),
                          ),
                          Positioned(
                            top: 10,
                            right: mapWidth * 0.12,
                            child: _viewBadge(
                              isVi ? 'MẶT SAU / BÊN' : 'BACK / SIDE',
                              isDark,
                            ),
                          ),
                          for (final item in kRunningInjuries)
                            _buildHotspotPin(
                              injury: item,
                              isSelected: item.id == _selectedInjuryId,
                              isVi: isVi,
                              isDark: isDark,
                              left: item.hotspotX * mapWidth,
                              top: item.hotspotY * mapHeight,
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: kRunningInjuries.map((item) {
              final isSelected = item.id == _selectedInjuryId;
              return InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => setState(() => _selectedInjuryId = item.id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? _voltLime
                        : (isDark
                              ? Colors.white.withValues(alpha: 0.06)
                              : Colors.black.withValues(alpha: 0.05)),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: isSelected
                          ? _voltLime
                          : borderColor,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected
                              ? const Color(0xFF0E1116)
                              : _hotspotAlert,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        item.bodyPart(isVi),
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected
                              ? const Color(0xFF0E1116)
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _viewBadge(String label, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.06)
            : Colors.black.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
          color: isDark ? Colors.white60 : Colors.black54,
        ),
      ),
    );
  }

  Widget _buildHotspotPin({
    required RunningInjury injury,
    required bool isSelected,
    required bool isVi,
    required bool isDark,
    required double left,
    required double top,
  }) {
    const double hitSize = 44;
    final pinColor = isSelected ? _voltLime : _hotspotAlert;

    return Positioned(
      left: left - hitSize / 2,
      top: top - hitSize / 2,
      child: Semantics(
        button: true,
        selected: isSelected,
        label: injury.bodyPart(isVi),
        child: Tooltip(
          message: injury.bodyPart(isVi),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _selectedInjuryId = injury.id),
            child: SizedBox(
              width: hitSize,
              height: hitSize,
              child: AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  final pulse = _pulseController.value;
                  final ringSize = isSelected ? 18 + (pulse * 22) : 20.0;
                  final ringOpacity = isSelected
                      ? (1.0 - pulse) * 0.75
                      : (isDark ? 0.32 : 0.26);

                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: ringSize,
                        height: ringSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: pinColor.withValues(alpha: ringOpacity * 0.45),
                          border: Border.all(
                            color: pinColor.withValues(alpha: ringOpacity),
                            width: isSelected ? 2 : 1.5,
                          ),
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: isSelected ? 16 : 12,
                        height: isSelected ? 16 : 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: pinColor,
                          boxShadow: [
                            BoxShadow(
                              color: pinColor.withValues(
                                alpha: isSelected ? 0.85 : 0.55,
                              ),
                              blurRadius: isSelected ? 14 : 8,
                              spreadRadius: isSelected ? 2 : 1,
                            ),
                          ],
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF0E1116)
                                : Colors.white.withValues(alpha: 0.9),
                            width: 2,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInjuryDetailCard({
    required Key key,
    required BuildContext context,
    required RunningInjury injury,
    required bool isVi,
    required bool isDark,
    required Color surfaceCard,
    required Color borderColor,
    required Color accentTextColor,
  }) {
    final theme = Theme.of(context);
    final exercises = injury.rehabExercises(isVi);

    return Container(
      key: key,
      decoration: BoxDecoration(
        color: surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _voltLime,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  injury.bodyPart(isVi).toUpperCase(),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: Color(0xFF0E1116),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.verified_outlined,
                size: 15,
                color: accentTextColor,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  isVi ? 'Y học thể thao quốc tế' : 'Evidence-Based Protocol',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: accentTextColor,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            injury.name(isVi),
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 16),
          _buildInfoSection(
            context: context,
            icon: Icons.healing_outlined,
            iconColor: accentTextColor,
            title: isVi ? 'Triệu chứng điển hình' : 'Key Symptoms',
            body: injury.symptoms(isVi),
          ),
          const SizedBox(height: 14),
          _buildInfoSection(
            context: context,
            icon: Icons.biotech_outlined,
            iconColor: accentTextColor,
            title: isVi
                ? 'Nguyên nhân cơ sinh học'
                : 'Biomechanical & Training Causes',
            body: injury.causes(isVi),
          ),
          const SizedBox(height: 18),
          Divider(color: borderColor, height: 1),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(
                Icons.fitness_center_rounded,
                size: 18,
                color: accentTextColor,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isVi
                      ? 'Phác đồ Phòng ngừa & Phục hồi từng bước'
                      : 'Step-by-Step Prevention & Rehab Exercises',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < exercises.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i == exercises.length - 1 ? 0 : 10,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    margin: const EdgeInsets.only(top: 1),
                    decoration: BoxDecoration(
                      color: _voltLime.withValues(alpha: isDark ? 0.18 : 0.4),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _voltLime.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: accentTextColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      exercises[i],
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _redFlagColor.withValues(alpha: isDark ? 0.14 : 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _redFlagColor.withValues(alpha: isDark ? 0.65 : 0.55),
                width: 1.4,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: _redFlagColor,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isVi
                            ? 'CẢNH BÁO CỜ ĐỎ — Ngừng chạy & đi khám ngay'
                            : 'RED FLAG WARNING — Stop Running & See a Doctor',
                        style: const TextStyle(
                          color: _redFlagColor,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  injury.redFlags(isVi),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    height: 1.45,
                    color: isDark
                        ? const Color(0xFFFFD8D8)
                        : const Color(0xFF7A1215),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.04)
                  : Colors.black.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.menu_book_rounded,
                  size: 16,
                  color: accentTextColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: theme.textTheme.bodySmall?.copyWith(
                        height: 1.4,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      children: [
                        TextSpan(
                          text: isVi ? 'Nguồn y khoa: ' : 'Medical Source: ',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        TextSpan(text: injury.sourceCitation),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String body,
  }) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 17, color: iconColor),
            const SizedBox(width: 7),
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          body,
          style: theme.textTheme.bodyMedium?.copyWith(
            height: 1.48,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildMedicalDisclaimerFooter({
    required BuildContext context,
    required bool isVi,
    required bool isDark,
    required Color borderColor,
  }) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.03)
            : Colors.black.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isVi
                  ? 'Miễn trừ trách nhiệm y tế: Nội dung trên RunCare chỉ mang tính tham khảo giáo dục thể thao dựa trên hướng dẫn lâm sàng quốc tế (JOSPT, BJSM, ACSM), không thay thế chẩn đoán hay điều trị của bác sĩ chuyên khoa hoặc chuyên gia vật lý trị liệu.'
                  : 'Medical Disclaimer: Content in RunCare is provided for sports-science education based on international guidelines (JOSPT, BJSM, ACSM) and does not replace professional medical diagnosis or individualized physical therapy.',
              style: theme.textTheme.bodySmall?.copyWith(
                height: 1.45,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom anatomical lower-body silhouette painter (Front + Back/Side runner legs)
/// aligned precisely with [RunningInjury.hotspotX] and [RunningInjury.hotspotY].
class _LowerBodyMapPainter extends CustomPainter {
  final bool isDark;
  final Color accentColor;

  const _LowerBodyMapPainter({
    required this.isDark,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Subtle diagnostic grid
    final gridPaint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withValues(alpha: 0.04)
      ..strokeWidth = 1;
    for (var i = 1; i < 6; i++) {
      final dx = w * i / 6;
      final dy = h * i / 6;
      canvas.drawLine(Offset(dx, 0), Offset(dx, h), gridPaint);
      canvas.drawLine(Offset(0, dy), Offset(w, dy), gridPaint);
    }

    // Center divider between Anterior (left) and Posterior-Lateral (right)
    final dividerPaint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(w * 0.50, h * 0.12), Offset(w * 0.50, h * 0.94), dividerPaint);

    final bodyFill = Paint()
      ..color = isDark
          ? const Color(0xFF232C3B)
          : const Color(0xFFD2DCE8)
      ..style = PaintingStyle.fill;

    final bodyStroke = Paint()
      ..color = isDark
          ? const Color(0xFF56657D)
          : const Color(0xFF6B7D94)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final detailStroke = Paint()
      ..color = accentColor.withValues(alpha: isDark ? 0.25 : 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    // 1. LEFT LEG — Anterior / Front view (Knee: 0.34,0.34 | Shin: 0.35,0.58 | Plantar: 0.30,0.90)
    final frontLeg = Path()
      ..moveTo(w * 0.25, h * 0.14)
      ..quadraticBezierTo(w * 0.23, h * 0.26, w * 0.28, h * 0.34) // outer thigh -> knee
      ..quadraticBezierTo(w * 0.26, h * 0.46, w * 0.28, h * 0.58) // lateral shin
      ..quadraticBezierTo(w * 0.29, h * 0.72, w * 0.29, h * 0.80) // outer ankle
      ..quadraticBezierTo(w * 0.21, h * 0.86, w * 0.20, h * 0.91) // forefoot outer
      ..quadraticBezierTo(w * 0.28, h * 0.94, w * 0.38, h * 0.91) // plantar arch base
      ..quadraticBezierTo(w * 0.40, h * 0.86, w * 0.39, h * 0.80) // inner ankle
      ..quadraticBezierTo(w * 0.41, h * 0.66, w * 0.41, h * 0.55) // medial shin
      ..quadraticBezierTo(w * 0.42, h * 0.42, w * 0.40, h * 0.34) // medial knee
      ..quadraticBezierTo(w * 0.43, h * 0.24, w * 0.42, h * 0.14) // inner thigh
      ..close();

    canvas.drawPath(frontLeg, bodyFill);
    canvas.drawPath(frontLeg, bodyStroke);

    // Patella / kneecap contour & tibia crest guide
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.34, h * 0.34),
        width: w * 0.08,
        height: h * 0.065,
      ),
      detailStroke,
    );
    canvas.drawLine(
      Offset(w * 0.35, h * 0.41),
      Offset(w * 0.34, h * 0.75),
      detailStroke,
    );
    // Plantar arch curve
    final archPath = Path()
      ..moveTo(w * 0.24, h * 0.90)
      ..quadraticBezierTo(w * 0.30, h * 0.87, w * 0.36, h * 0.90);
    canvas.drawPath(archPath, detailStroke);

    // 2. RIGHT LEG — Posterior-Lateral view (Achilles: 0.66,0.72 | Ankle: 0.72,0.84)
    final backLeg = Path()
      ..moveTo(w * 0.58, h * 0.14)
      ..quadraticBezierTo(w * 0.57, h * 0.25, w * 0.60, h * 0.35) // anterior-side thigh
      ..quadraticBezierTo(w * 0.59, h * 0.47, w * 0.61, h * 0.58) // calf front contour
      ..quadraticBezierTo(w * 0.62, h * 0.68, w * 0.63, h * 0.76) // lower tendon front
      ..quadraticBezierTo(w * 0.61, h * 0.84, w * 0.63, h * 0.90) // heel back
      ..quadraticBezierTo(w * 0.71, h * 0.93, w * 0.81, h * 0.91) // sole toward toes
      ..quadraticBezierTo(w * 0.83, h * 0.86, w * 0.75, h * 0.82) // dorsum of foot
      ..quadraticBezierTo(w * 0.73, h * 0.74, w * 0.73, h * 0.64) // lateral ankle/lower leg
      ..quadraticBezierTo(w * 0.77, h * 0.50, w * 0.74, h * 0.36) // gastrocnemius belly
      ..quadraticBezierTo(w * 0.76, h * 0.24, w * 0.73, h * 0.14) // hamstring
      ..close();

    canvas.drawPath(backLeg, bodyFill);
    canvas.drawPath(backLeg, bodyStroke);

    // Calf & Achilles tendon guide line
    final achillesPath = Path()
      ..moveTo(w * 0.68, h * 0.44)
      ..quadraticBezierTo(w * 0.67, h * 0.58, w * 0.66, h * 0.72)
      ..lineTo(w * 0.65, h * 0.86);
    canvas.drawPath(achillesPath, detailStroke);

    // Lateral malleolus guide circle
    canvas.drawCircle(
      Offset(w * 0.72, h * 0.84),
      w * 0.025,
      detailStroke,
    );
  }

  @override
  bool shouldRepaint(covariant _LowerBodyMapPainter oldDelegate) {
    return oldDelegate.isDark != isDark ||
        oldDelegate.accentColor != accentColor;
  }
}
