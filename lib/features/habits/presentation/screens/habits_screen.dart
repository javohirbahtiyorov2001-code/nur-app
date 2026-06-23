import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/habits_provider.dart';
import '../../../../core/services/app_provider.dart';
import 'package:nur_app/l10n/app_localizations.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final habits = context.watch<HabitsProvider>();
    final app = context.watch<AppProvider>();
    final lang = app.locale.languageCode;
    final pct = habits.totalHabits > 0 ? habits.completedToday / habits.totalHabits : 0.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.habitTracker,
          style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
      ),
      body: habits.loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
              children: [
                // Summary card
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 16),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                      colors: [Color(0xFF162E1C), Color(0xFF0D1F12)]),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border)),
                  child: Stack(children: [
                    Positioned(top: 0, left: 16, right: 16,
                      child: Container(height: 1,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(colors: [
                            Colors.transparent, AppColors.accentDim, Colors.transparent])))),
                    Column(children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('${habits.completedToday}',
                            style: const TextStyle(color: AppColors.accent,
                              fontSize: 40, fontWeight: FontWeight.w700, height: 1)),
                          Text('of ${habits.totalHabits} completed',
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                        ]),
                        Text('${(pct * 100).round()}%',
                          style: const TextStyle(color: AppColors.textSecondary,
                            fontSize: 28, fontWeight: FontWeight.w300)),
                      ]),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: pct.clamp(0.0, 1.0),
                          minHeight: 6,
                          backgroundColor: AppColors.surfaceLight,
                          valueColor: const AlwaysStoppedAnimation(AppColors.accent))),
                    ]),
                  ])),

                ...habits.habits.map((h) => _HabitCard(
                  habit: h, lang: lang,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    context.read<HabitsProvider>().toggle(h);
                  },
                )),
              ],
            ),
    );
  }
}

class _HabitCard extends StatelessWidget {
  final Habit habit;
  final String lang;
  final VoidCallback onTap;
  const _HabitCard({required this.habit, required this.lang, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: habit.completedToday ? const Color(0xFF0D1F12) : AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: habit.completedToday ? AppColors.greenDim : AppColors.border)),
        child: Row(children: [
          Text(habit.icon, style: const TextStyle(fontSize: 26)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(habit.title(lang),
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
                color: habit.completedToday ? AppColors.textMuted : AppColors.textPrimary,
                decoration: habit.completedToday ? TextDecoration.lineThrough : null,
                decorationColor: AppColors.textMuted)),
            const SizedBox(height: 3),
            Text(habit.reference,
              style: const TextStyle(color: AppColors.textDim, fontSize: 11)),
          ])),
          if (habit.streak > 0) ...[
            Column(children: [
              const Text('🔥', style: TextStyle(fontSize: 16)),
              Text('${habit.streak}',
                style: const TextStyle(color: AppColors.accent, fontSize: 11,
                  fontWeight: FontWeight.w700)),
            ]),
            const SizedBox(width: 12),
          ],
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Container(
              key: ValueKey(habit.completedToday),
              width: 28, height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: habit.completedToday
                  ? const LinearGradient(colors: [AppColors.primaryLight, AppColors.green])
                  : null,
                border: habit.completedToday ? null
                  : Border.all(color: AppColors.border, width: 1.5)),
              child: habit.completedToday
                ? const Icon(Icons.check, color: AppColors.accent, size: 16)
                : null),
          ),
        ]),
      ),
    );
  }
}
