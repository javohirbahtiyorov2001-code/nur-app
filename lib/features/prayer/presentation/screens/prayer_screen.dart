import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:adhan/adhan.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_utils.dart';
import '../../data/prayer_provider.dart';
import 'package:nur_app/l10n/app_localizations.dart';

class PrayerScreen extends StatelessWidget {
  const PrayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final prayer = context.watch<PrayerProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.prayerTimes,
          style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
      ),
      body: prayer.loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
          : prayer.prayerTimes == null
              ? _ErrorWidget(onRetry: () => context.read<PrayerProvider>().loadPrayerTimes())
              : _PrayerContent(times: prayer.prayerTimes!, nextName: prayer.nextPrayerName),
    );
  }
}

class _PrayerContent extends StatelessWidget {
  final PrayerTimes times;
  final String nextName;
  const _PrayerContent({required this.times, required this.nextName});

  @override
  Widget build(BuildContext context) {
    final prayers = [
      ('Fajr', times.fajr, '🌄', 'Dawn prayer'),
      ('Sunrise', times.sunrise, '🌅', 'No prayer'),
      ('Dhuhr', times.dhuhr, '☀️', 'Midday prayer'),
      ('Asr', times.asr, '🌤', 'Afternoon prayer'),
      ('Maghrib', times.maghrib, '🌇', 'Sunset prayer'),
      ('Isha', times.isha, '🌙', 'Night prayer'),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      children: [
        // Date banner
        Container(
          margin: const EdgeInsets.symmetric(vertical: 16),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [Color(0xFF0D2B1A), Color(0xFF111A13)]),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border)),
          child: Stack(children: [
            Positioned(top: 0, left: 16, right: 16,
              child: Container(height: 1,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [
                    Colors.transparent, AppColors.accentDim, Colors.transparent])))),
            Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
              Text(NurDateUtils.formatDate(DateTime.now()),
                style: const TextStyle(color: AppColors.textPrimary,
                  fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              const Text('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                style: TextStyle(color: AppColors.accent, fontSize: 15)),
            ]),
          ])),

        ...prayers.map((p) => _PrayerTile(
          name: p.$1, time: p.$2, emoji: p.$3,
          subtitle: p.$4, isNext: p.$1 == nextName)),
      ],
    );
  }
}

class _PrayerTile extends StatelessWidget {
  final String name, emoji, subtitle;
  final DateTime time;
  final bool isNext;
  const _PrayerTile({required this.name, required this.time,
    required this.emoji, required this.subtitle, required this.isNext});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isNext ? const Color(0xFF162E1C) : AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isNext ? AppColors.green : AppColors.border,
          width: isNext ? 1.5 : 1)),
      child: Stack(children: [
        if (isNext)
          Positioned(top: 0, left: 12, right: 12,
            child: Container(height: 1,
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [
                  Colors.transparent, AppColors.accentDim, Colors.transparent])))),
        Row(children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              color: isNext ? AppColors.accentGlow : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(14)),
            child: Center(child: Text(emoji, style: const TextStyle(fontSize: 24)))),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: TextStyle(
              color: isNext ? AppColors.textPrimary : AppColors.textSecondary,
              fontWeight: isNext ? FontWeight.w600 : FontWeight.w500,
              fontSize: 15)),
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
          ])),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(NurDateUtils.formatTime(time),
              style: TextStyle(
                color: isNext ? AppColors.accent : AppColors.textSecondary,
                fontWeight: isNext ? FontWeight.w700 : FontWeight.w400,
                fontSize: 17,
                fontFeatures: const [FontFeature.tabularFigures()])),
            if (isNext) ...[
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.accentGlow,
                  borderRadius: BorderRadius.circular(6)),
                child: const Text('NEXT', style: TextStyle(
                  color: AppColors.accent, fontSize: 9, letterSpacing: 1,
                  fontWeight: FontWeight.w600))),
            ],
          ]),
        ]),
      ]),
    );
  }
}

class _ErrorWidget extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorWidget({required this.onRetry});
  @override
  Widget build(BuildContext context) {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Text('🕌', style: TextStyle(fontSize: 60)),
      const SizedBox(height: 16),
      const Text('Could not get location',
        style: TextStyle(color: AppColors.textSecondary)),
      const SizedBox(height: 16),
      ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
    ]));
  }
}
