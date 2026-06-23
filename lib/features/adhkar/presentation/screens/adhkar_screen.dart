import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/adhkar_provider.dart';
import 'package:nur_app/l10n/app_localizations.dart';

class AdhkarScreen extends StatelessWidget {
  const AdhkarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final adhkar = context.watch<AdhkarProvider>();

    final categories = [
      ('morning', l10n.morningAdhkar, '🌅'),
      ('evening', l10n.eveningAdhkar, '🌙'),
      ('afterPrayer', l10n.afterPrayer, '🤲'),
      ('sleep', l10n.sleep, '😴'),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(l10n.adhkar,
          style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
        actions: [
          GestureDetector(
            onTap: () { adhkar.reset(); HapticFeedback.mediumImpact(); },
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              width: 36, height: 36,
              decoration: BoxDecoration(color: AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border)),
              child: const Icon(Icons.refresh_rounded, color: AppColors.textMuted, size: 18)),
          ),
        ],
      ),
      body: Column(children: [
        // Category chips
        SizedBox(
          height: 52,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: categories.length,
            itemBuilder: (_, i) {
              final cat = categories[i];
              final isActive = adhkar.activeCategory == cat.$1;
              return GestureDetector(
                onTap: () { adhkar.setCategory(cat.$1); HapticFeedback.selectionClick(); },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: isActive ? AppColors.accent : AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isActive ? AppColors.accent : AppColors.border)),
                  child: Row(children: [
                    Text(cat.$3, style: const TextStyle(fontSize: 14)),
                    const SizedBox(width: 6),
                    Text(cat.$2, style: TextStyle(
                      color: isActive ? AppColors.background : AppColors.textSecondary,
                      fontWeight: FontWeight.w500, fontSize: 12)),
                  ])),
              );
            },
          ),
        ),

        // All done banner
        if (adhkar.allDone)
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.greenGlow,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.greenDim)),
            child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.check_circle, color: AppColors.success, size: 18),
              SizedBox(width: 8),
              Text('All adhkar completed! ما شاء الله',
                style: TextStyle(color: AppColors.success, fontWeight: FontWeight.w500)),
            ])),

        Expanded(
          child: adhkar.loading
            ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                itemCount: adhkar.current.length,
                itemBuilder: (_, i) => _DhikrCard(dhikr: adhkar.current[i]),
              ),
        ),
      ]),
    );
  }
}

class _DhikrCard extends StatelessWidget {
  final Dhikr dhikr;
  const _DhikrCard({required this.dhikr});

  @override
  Widget build(BuildContext context) {
    final adhkar = context.read<AdhkarProvider>();
    final isDone = dhikr.isDone;

    return GestureDetector(
      onTap: () {
        if (!isDone) {
          HapticFeedback.lightImpact();
          adhkar.tap(dhikr);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: isDone ? const Color(0xFF0D1F12) : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDone ? AppColors.greenDim : AppColors.border)),
        child: Stack(children: [
          // Top shine
          Positioned(top: 0, left: 24, right: 24,
            child: Container(height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [
                  Colors.transparent,
                  isDone ? AppColors.greenDim : AppColors.accentDim.withAlpha(80),
                  Colors.transparent])))),

          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              // Arabic
              Text(dhikr.arabic,
                style: const TextStyle(fontSize: 20, height: 1.9,
                  color: AppColors.textPrimary, fontWeight: FontWeight.w400),
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl),
              const SizedBox(height: 10),
              // Transliteration
              Text(dhikr.transliteration,
                style: const TextStyle(color: AppColors.accent, fontSize: 12,
                  fontStyle: FontStyle.italic),
                textAlign: TextAlign.right),
              const SizedBox(height: 6),
              // Translation
              Text(dhikr.translation,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12, height: 1.5),
                textAlign: TextAlign.right),

              // Benefit hint
              if (dhikr.benefit.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.accentGlow,
                    borderRadius: BorderRadius.circular(10)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.auto_awesome, color: AppColors.accent, size: 12),
                    const SizedBox(width: 6),
                    Flexible(child: Text(dhikr.benefit,
                      style: const TextStyle(color: AppColors.accentDim, fontSize: 10),
                      textAlign: TextAlign.right)),
                  ])),
              ],

              const SizedBox(height: 14),
              // Footer
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(dhikr.reference,
                  style: const TextStyle(color: AppColors.textDim, fontSize: 10)),
                Row(children: [
                  if (dhikr.totalCount > 1) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: isDone ? AppColors.greenGlow : AppColors.accentGlow,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isDone ? AppColors.greenDim : AppColors.accentDim.withAlpha(100))),
                      child: Text('${dhikr.currentCount} / ${dhikr.totalCount}',
                        style: TextStyle(
                          color: isDone ? AppColors.success : AppColors.accent,
                          fontWeight: FontWeight.w700, fontSize: 12))),
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: isDone ? AppColors.greenGlow : AppColors.accentGlow,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isDone ? AppColors.greenDim : AppColors.accentDim.withAlpha(100))),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(isDone ? Icons.check_circle : Icons.touch_app_outlined,
                          color: isDone ? AppColors.success : AppColors.accent, size: 14),
                        const SizedBox(width: 4),
                        Text(isDone ? 'Done' : 'Tap',
                          style: TextStyle(
                            color: isDone ? AppColors.success : AppColors.accent,
                            fontSize: 11, fontWeight: FontWeight.w600)),
                      ])),
                  ],
                ]),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}
