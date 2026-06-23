import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../prayer/data/prayer_provider.dart';
import '../../../habits/data/habits_provider.dart';
import '../../../adhkar/data/adhkar_provider.dart';
import 'package:nur_app/l10n/app_localizations.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prayer = context.watch<PrayerProvider>();
    final habits = context.watch<HabitsProvider>();
    final adhkar = context.watch<AdhkarProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _HeroHeader(prayer: prayer)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 16),
                _ProgressRow(habits: habits, adhkar: adhkar),
                const SizedBox(height: 24),
                const _SectionLabel('QUICK ACCESS'),
                const SizedBox(height: 12),
                const _QuickGrid(),
                const SizedBox(height: 24),
                const _SectionLabel("TODAY'S HABITS"),
                const SizedBox(height: 12),
                _HabitsPreview(habits: habits),
                const SizedBox(height: 100),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroHeader extends StatefulWidget {
  final PrayerProvider prayer;
  const _HeroHeader({required this.prayer});
  @override
  State<_HeroHeader> createState() => _HeroHeaderState();
}

class _HeroHeaderState extends State<_HeroHeader> {
  late Timer _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _remaining = widget.prayer.timeUntilNext;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _remaining = widget.prayer.timeUntilNext);
    });
  }

  @override
  void dispose() { _timer.cancel(); super.dispose(); }

  String _fmt(Duration d) {
    if (d.inHours > 0) return '${d.inHours}h ${d.inMinutes.remainder(60)}m';
    return '${d.inMinutes}m ${d.inSeconds.remainder(60)}s';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0D2B1A), AppColors.background],
          stops: [0.0, 0.85],
        ),
      ),
      child: Stack(
        children: [
          Positioned(top: -60, right: -40,
            child: Container(width: 220, height: 220,
              decoration: const BoxDecoration(shape: BoxShape.circle,
                gradient: RadialGradient(colors: [Color(0x20D4A853), Colors.transparent])))),
          Positioned(bottom: 0, left: -30,
            child: Container(width: 140, height: 140,
              decoration: const BoxDecoration(shape: BoxShape.circle,
                gradient: RadialGradient(colors: [Color(0x182D6A4F), Colors.transparent])))),
          Positioned(top: 30, right: 16,
            child: Opacity(opacity: 0.04,
              child: CustomPaint(size: const Size(120, 120), painter: _StarPainter()))),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(l10n.assalamualaikum.toUpperCase(),
                          style: const TextStyle(color: AppColors.accent, fontSize: 10,
                            letterSpacing: 2, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 4),
                        Text(NurDateUtils.formatDate(now),
                          style: const TextStyle(color: AppColors.textPrimary,
                            fontSize: 18, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        const Text('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                          style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                      ]),
                      GestureDetector(
                        onTap: () => context.go('/settings'),
                        child: Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border)),
                          child: const Icon(Icons.settings_outlined,
                            color: AppColors.textMuted, size: 20))),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Prayer card
                  Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft, end: Alignment.bottomRight,
                        colors: [Color(0xFF162E1C), Color(0xFF0D1F12)]),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border)),
                    child: Stack(children: [
                      Positioned(top: 0, left: 20, right: 20,
                        child: Container(height: 1,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(colors: [
                              Colors.transparent, AppColors.accentDim, Colors.transparent])))),
                      Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.accentGlow,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.accentDim.withAlpha(100))),
                            child: Text(l10n.nextPrayer.toUpperCase(),
                              style: const TextStyle(color: AppColors.accent, fontSize: 9,
                                letterSpacing: 1.5, fontWeight: FontWeight.w600))),
                          const SizedBox(height: 12),
                          Row(children: [
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(widget.prayer.loading ? '—' : widget.prayer.nextPrayerName,
                                  style: const TextStyle(color: AppColors.textPrimary,
                                    fontSize: 26, fontWeight: FontWeight.w700, height: 1)),
                                const SizedBox(height: 4),
                                const Text('Next prayer',
                                  style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                              ])),
                            Text(NurDateUtils.formatTime(now),
                              style: const TextStyle(color: AppColors.accent, fontSize: 28,
                                fontWeight: FontWeight.w700, letterSpacing: -1)),
                          ]),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(color: AppColors.accentGlow,
                              borderRadius: BorderRadius.circular(12)),
                            child: Row(children: [
                              const Icon(Icons.access_time_rounded,
                                color: AppColors.accent, size: 16),
                              const SizedBox(width: 8),
                              const Text('Time remaining  ',
                                style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                              Text(_fmt(_remaining),
                                style: const TextStyle(color: AppColors.accent, fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: [FontFeature.tabularFigures()])),
                            ])),
                        ])),
                    ])),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.accent..style = PaintingStyle.stroke..strokeWidth = 1.2;
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.45;
    final path = Path();
    for (int i = 0; i < 8; i++) {
      final angle = (i * math.pi / 4) - math.pi / 2;
      final innerAngle = angle + math.pi / 8;
      final x1 = cx + r * math.cos(angle);
      final y1 = cy + r * math.sin(angle);
      final x2 = cx + (r * 0.4) * math.cos(innerAngle);
      final y2 = cy + (r * 0.4) * math.sin(innerAngle);
      if (i == 0) path.moveTo(x1, y1); else path.lineTo(x1, y1);
      path.lineTo(x2, y2);
    }
    path.close();
    canvas.drawPath(path, paint);
    canvas.drawCircle(Offset(cx, cy), r * 1.15, paint..strokeWidth = 0.5);
  }
  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
    style: const TextStyle(color: AppColors.textMuted, fontSize: 10,
      letterSpacing: 2, fontWeight: FontWeight.w600));
}

class _ProgressRow extends StatelessWidget {
  final HabitsProvider habits;
  final AdhkarProvider adhkar;
  const _ProgressRow({required this.habits, required this.adhkar});
  @override
  Widget build(BuildContext context) {
    final hP = habits.totalHabits > 0 ? habits.completedToday / habits.totalHabits : 0.0;
    final aP = adhkar.current.isNotEmpty ? adhkar.completedCount / adhkar.current.length : 0.0;
    return Row(children: [
      Expanded(child: _RingCard(label: 'HABITS', percent: hP,
        value: '${habits.completedToday}/${habits.totalHabits}', color: AppColors.accent)),
      const SizedBox(width: 10),
      Expanded(child: _RingCard(label: 'ADHKAR', percent: aP,
        value: '${adhkar.completedCount}/${adhkar.current.length}', color: AppColors.green)),
      const SizedBox(width: 10),
      Expanded(child: const _RingCard(label: 'QURAN', percent: 0.4,
        value: '2/5', color: AppColors.purple)),
    ]);
  }
}

class _RingCard extends StatelessWidget {
  final String label, value;
  final double percent;
  final Color color;
  const _RingCard({required this.label, required this.percent,
    required this.value, required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border)),
      child: Column(children: [
        SizedBox(width: 52, height: 52,
          child: CustomPaint(
            painter: _RingPainter(percent: percent.clamp(0, 1), color: color),
            child: Center(child: Text(value,
              style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700))))),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 9, letterSpacing: 1.5)),
      ]),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double percent;
  final Color color;
  const _RingPainter({required this.percent, required this.color});
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2 - 4;
    canvas.drawCircle(Offset(cx, cy), r,
      Paint()..color = AppColors.border..style = PaintingStyle.stroke..strokeWidth = 4);
    if (percent > 0) {
      canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: r),
        -math.pi / 2, 2 * math.pi * percent, false,
        Paint()..color = color..style = PaintingStyle.stroke
          ..strokeWidth = 4..strokeCap = StrokeCap.round);
    }
  }
  @override
  bool shouldRepaint(covariant _RingPainter old) => old.percent != percent;
}

class _QuickGrid extends StatelessWidget {
  const _QuickGrid();
  @override
  Widget build(BuildContext context) {
    final items = const [
      ('📿', 'Morning Adhkar', '3 of 7 done', '/adhkar'),
      ('🕌', 'Prayer Times', '5 prayers today', '/prayer'),
      ('📖', 'Quran', 'Al-Baqarah', '/quran'),
      ('✅', 'Habits', 'Track today', '/habits'),
    ];
    final colors = [AppColors.accentGlow, AppColors.greenGlow, AppColors.purpleGlow, AppColors.accentGlow];
    return GridView.count(
      crossAxisCount: 2, shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.7,
      children: List.generate(items.length, (i) {
        final item = items[i];
        return GestureDetector(
          onTap: () => context.go(item.$4),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border)),
            child: Stack(children: [
              Positioned(top: -8, right: -8,
                child: Container(width: 50, height: 50,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: colors[i]))),
              Column(crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(item.$1, style: const TextStyle(fontSize: 24)),
                  const SizedBox(height: 6),
                  Text(item.$2, style: const TextStyle(color: AppColors.textSecondary,
                    fontSize: 12, fontWeight: FontWeight.w500)),
                  Text(item.$3, style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
                ]),
            ]),
          ),
        );
      }),
    );
  }
}

class _HabitsPreview extends StatelessWidget {
  final HabitsProvider habits;
  const _HabitsPreview({required this.habits});
  @override
  Widget build(BuildContext context) {
    final top = habits.habits.take(4).toList();
    return Container(
      decoration: BoxDecoration(color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border)),
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 4),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Today', style: TextStyle(color: AppColors.textSecondary,
              fontWeight: FontWeight.w500)),
            TextButton(
              onPressed: () => context.go('/habits'),
              style: TextButton.styleFrom(foregroundColor: AppColors.accent,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
              child: const Text('See all', style: TextStyle(fontSize: 12))),
          ])),
        ...top.map((h) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
          child: Row(children: [
            Container(
              width: 26, height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: h.completedToday ? const LinearGradient(
                  colors: [AppColors.primaryLight, AppColors.green]) : null,
                border: h.completedToday ? null
                  : Border.all(color: AppColors.border, width: 1.5)),
              child: h.completedToday
                ? const Icon(Icons.check, color: AppColors.accent, size: 14) : null),
            const SizedBox(width: 12),
            Text(h.icon, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 10),
            Expanded(child: Text(h.titleEn,
              style: TextStyle(
                color: h.completedToday ? AppColors.textMuted : AppColors.textSecondary,
                fontSize: 13,
                decoration: h.completedToday ? TextDecoration.lineThrough : null))),
            if (h.streak > 0) Text('🔥 ${h.streak}',
              style: const TextStyle(color: AppColors.accent, fontSize: 11)),
          ]))),
        const SizedBox(height: 8),
      ]),
    );
  }
}
