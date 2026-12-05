import 'package:flutter/material.dart';
import 'package:runcare_app/features/academy/academy_data.dart';

class AcademyScreen extends StatelessWidget {
  final Locale locale;

  const AcademyScreen({super.key, required this.locale});

  static const Color _voltLime = Color(0xFFC8FF00);
  static const Color _lightLimeText = Color(0xFF4B7700);

  IconData _iconForName(String iconName) {
    switch (iconName) {
      case 'accessibility_new':
        return Icons.accessibility_new_rounded;
      case 'sports_martial_arts':
        return Icons.sports_martial_arts_rounded;
      case 'directions_run':
        return Icons.directions_run_rounded;
      case 'air':
        return Icons.air_rounded;
      case 'local_fire_department':
        return Icons.local_fire_department_rounded;
      case 'self_improvement':
        return Icons.self_improvement_rounded;
      default:
        return Icons.fitness_center_rounded;
    }
  }

  void _openTechniqueDetail(BuildContext context, TechniqueGuide guide) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _TechniqueDetailSheet(
        guide: guide,
        icon: _iconForName(guide.iconName),
        isVi: locale.languageCode == 'vi',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isVi = locale.languageCode == 'vi';
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = isDark ? _voltLime : _lightLimeText;

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 640 ? 3 : 2;

        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              sliver: SliverToBoxAdapter(
                child: _AcademyHeaderBanner(
                  isVi: isVi,
                  isDark: isDark,
                  accentColor: accentColor,
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Container(
                      width: 4,
                      height: 18,
                      decoration: BoxDecoration(
                        color: isDark ? _voltLime : _lightLimeText,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isVi
                            ? '6 Kỹ Thuật Nền Tảng Chuẩn Quốc Tế'
                            : '6 Core Evidence-Based Techniques',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(
                          alpha: isDark ? 0.14 : 0.10,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: accentColor.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Text(
                        '${kRunningTechniques.length} ${isVi ? 'bài học' : 'guides'}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: accentColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 196,
                ),
                delegate: SliverChildBuilderDelegate((context, index) {
                  final guide = kRunningTechniques[index];
                  return _TechniqueCard(
                    index: index,
                    guide: guide,
                    icon: _iconForName(guide.iconName),
                    isVi: isVi,
                    isDark: isDark,
                    accentColor: accentColor,
                    borderColor: colorScheme.outlineVariant.withValues(
                      alpha: isDark ? 0.45 : 0.70,
                    ),
                    onTap: () => _openTechniqueDetail(context, guide),
                  );
                }, childCount: kRunningTechniques.length),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AcademyHeaderBanner extends StatelessWidget {
  final bool isVi;
  final bool isDark;
  final Color accentColor;

  const _AcademyHeaderBanner({
    required this.isVi,
    required this.isDark,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  const Color(0xFF1A2210),
                  colorScheme.surfaceContainerHigh,
                ]
              : [
                  const Color(0xFFF3FBE2),
                  colorScheme.surfaceContainerLowest,
                ],
        ),
        border: Border.all(
          color: accentColor.withValues(alpha: isDark ? 0.38 : 0.45),
        ),
      ),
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
                  color: AcademyScreen._voltLime,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.school_rounded,
                      size: 14,
                      color: Colors.black,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      isVi ? 'RUNCARE ACADEMY' : 'RUNCARE ACADEMY',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: Colors.black,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Icon(
                Icons.verified_outlined,
                size: 18,
                color: accentColor,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            isVi
                ? 'Chạy Đúng Kỹ Thuật, Bền Bỉ & Giảm Chấn Thương'
                : 'Evidence-Based Running Form & Injury Prevention',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.2,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isVi
                ? 'Tổng hợp kiến thức khoa học thể thao từ World Athletics, ACSM, JOSPT & NSCA giúp bạn tối ưu hiệu suất từng bước chạy.'
                : 'Distilled from World Athletics, ACSM, JOSPT, and NSCA guidelines to help you run smoother, faster, and safer.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: colorScheme.surface.withValues(alpha: isDark ? 0.55 : 0.85),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.graphic_eq_rounded,
                  size: 18,
                  color: accentColor,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    isVi
                        ? 'Mẹo Audio Cue: Mở từng thẻ để nghe thử khẩu lệnh ngắn giúp tự chỉnh form ngay khi đang chạy.'
                        : 'Audio Cue Tip: Tap any card to preview concise voice cues you can recall mid-run to reset your form.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w500,
                      height: 1.35,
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
}

class _TechniqueCard extends StatelessWidget {
  final int index;
  final TechniqueGuide guide;
  final IconData icon;
  final bool isVi;
  final bool isDark;
  final Color accentColor;
  final Color borderColor;
  final VoidCallback onTap;

  const _TechniqueCard({
    required this.index,
    required this.guide,
    required this.icon,
    required this.isVi,
    required this.isDark,
    required this.accentColor,
    required this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final stepNumber = (index + 1).toString().padLeft(2, '0');

    return Material(
      color: colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AcademyScreen._voltLime.withValues(alpha: 0.16)
                          : AcademyScreen._voltLime.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: accentColor.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Icon(
                      icon,
                      size: 22,
                      color: isDark ? AcademyScreen._voltLime : Colors.black87,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    stepNumber,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: accentColor,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                guide.title(isVi),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: Text(
                  guide.subtitle(isVi),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    height: 1.3,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.volume_up_rounded,
                    size: 14,
                    color: accentColor,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      isVi ? 'Xem chi tiết & Cue' : 'Guide & Audio Cue',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: accentColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 12,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TechniqueDetailSheet extends StatefulWidget {
  final TechniqueGuide guide;
  final IconData icon;
  final bool isVi;

  const _TechniqueDetailSheet({
    required this.guide,
    required this.icon,
    required this.isVi,
  });

  @override
  State<_TechniqueDetailSheet> createState() => _TechniqueDetailSheetState();
}

class _TechniqueDetailSheetState extends State<_TechniqueDetailSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;
  bool _isPreviewing = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.18).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _triggerAudioCuePreview() async {
    final cueText = widget.guide.audioCue(widget.isVi);

    setState(() => _isPreviewing = true);
    _pulseController.repeat(reverse: true);

    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        content: Row(
          children: [
            const Icon(
              Icons.graphic_eq_rounded,
              color: AcademyScreen._voltLime,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '"$cueText"',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );

    await Future<void>.delayed(const Duration(milliseconds: 2600));
    if (!mounted) return;
    _pulseController.stop();
    _pulseController.reset();
    setState(() => _isPreviewing = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = isDark
        ? AcademyScreen._voltLime
        : AcademyScreen._lightLimeText;
    final isVi = widget.isVi;
    final guide = widget.guide;

    return DraggableScrollableSheet(
      initialChildSize: 0.86,
      minChildSize: 0.55,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(
              top: BorderSide(
                color: accentColor.withValues(alpha: isDark ? 0.35 : 0.45),
              ),
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                  children: [
                    // Title Header
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: isDark
                                ? AcademyScreen._voltLime.withValues(
                                    alpha: 0.16,
                                  )
                                : AcademyScreen._voltLime.withValues(
                                    alpha: 0.55,
                                  ),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: accentColor.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Icon(
                            widget.icon,
                            size: 28,
                            color: isDark
                                ? AcademyScreen._voltLime
                                : Colors.black87,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                guide.title(isVi),
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                guide.subtitle(isVi),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close_rounded),
                          tooltip: isVi ? 'Đóng' : 'Close',
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Audio Cue Banner with Pulse Preview
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        color: isDark
                            ? const Color(0xFF1A2210)
                            : const Color(0xFFF3FBE2),
                        border: Border.all(
                          color: _isPreviewing
                              ? AcademyScreen._voltLime
                              : accentColor.withValues(alpha: 0.4),
                          width: _isPreviewing ? 1.8 : 1.0,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              ScaleTransition(
                                scale: _pulseAnimation,
                                child: Container(
                                  width: 32,
                                  height: 32,
                                  decoration: const BoxDecoration(
                                    color: AcademyScreen._voltLime,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    _isPreviewing
                                        ? Icons.graphic_eq_rounded
                                        : Icons.record_voice_over_rounded,
                                    size: 18,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  isVi
                                      ? 'KHẨU LỆNH CHỈNH FORM (AUDIO CUE)'
                                      : 'IN-RUN AUDIO CUE',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: accentColor,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '"${guide.audioCue(isVi)}"',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: _triggerAudioCuePreview,
                              style: FilledButton.styleFrom(
                                backgroundColor: AcademyScreen._voltLime,
                                foregroundColor: Colors.black,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                  horizontal: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: Icon(
                                _isPreviewing
                                    ? Icons.graphic_eq_rounded
                                    : Icons.play_arrow_rounded,
                              ),
                              label: Text(
                                _isPreviewing
                                    ? (isVi
                                          ? 'Đang phát mô phỏng Audio Cue...'
                                          : 'Playing Audio Cue Preview...')
                                    : (isVi
                                          ? 'Nghe thử Audio Cue'
                                          : 'Play Audio Cue Preview'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Key Points Section
                    _SectionTitle(
                      icon: Icons.check_circle_outline_rounded,
                      title: isVi ? 'Điểm kỹ thuật cốt lõi' : 'Key Points',
                      color: accentColor,
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: colorScheme.outlineVariant.withValues(
                            alpha: 0.5,
                          ),
                        ),
                      ),
                      child: Column(
                        children: [
                          for (
                            var i = 0;
                            i < guide.keyPoints(isVi).length;
                            i++
                          ) ...[
                            if (i > 0) const SizedBox(height: 10),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 22,
                                  height: 22,
                                  margin: const EdgeInsets.only(top: 1),
                                  decoration: BoxDecoration(
                                    color: accentColor.withValues(alpha: 0.16),
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '${i + 1}',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: accentColor,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    guide.keyPoints(isVi)[i],
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      height: 1.45,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Common Mistake to Avoid
                    _InfoCalloutCard(
                      icon: Icons.warning_amber_rounded,
                      title: isVi
                          ? 'Lỗi thường gặp cần tránh'
                          : 'Common Mistake to Avoid',
                      body: guide.commonMistake(isVi),
                      tintColor: isDark
                          ? const Color(0xFFFF8A65)
                          : const Color(0xFFC62828),
                    ),
                    const SizedBox(height: 14),

                    // Practice Drill
                    _InfoCalloutCard(
                      icon: Icons.timer_outlined,
                      title: isVi ? 'Bài tập thực hành (Drill)' : 'Practice Drill',
                      body: guide.drill(isVi),
                      tintColor: accentColor,
                    ),
                    const SizedBox(height: 18),

                    // Source Citation Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHighest.withValues(
                          alpha: isDark ? 0.55 : 0.7,
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: colorScheme.outlineVariant.withValues(
                            alpha: 0.6,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.menu_book_rounded,
                            size: 18,
                            color: accentColor,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isVi
                                      ? 'NGUỒN THAM KHẢO QUỐC TẾ'
                                      : 'AUTHORITATIVE SOURCE',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  guide.sourceCitation,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;

  const _SectionTitle({
    required this.icon,
    required this.title,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _InfoCalloutCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final Color tintColor;

  const _InfoCalloutCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.tintColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tintColor.withValues(alpha: isDark ? 0.10 : 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: tintColor.withValues(alpha: isDark ? 0.35 : 0.30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: tintColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: tintColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
          ),
        ],
      ),
    );
  }
}
