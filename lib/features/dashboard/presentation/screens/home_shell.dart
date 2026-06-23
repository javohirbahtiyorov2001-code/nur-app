import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:nur_app/l10n/app_localizations.dart';

class HomeShell extends StatelessWidget {
  final Widget child;
  const HomeShell({super.key, required this.child});

  int _idx(BuildContext context) {
    final loc = GoRouterState.of(context).uri.path;
    if (loc.startsWith('/home')) return 0;
    if (loc.startsWith('/prayer')) return 1;
    if (loc.startsWith('/adhkar')) return 2;
    if (loc.startsWith('/quran')) return 3;
    if (loc.startsWith('/habits')) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final idx = _idx(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0C1510),
          border: Border(top: BorderSide(color: AppColors.divider, width: 1))),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded,
                  label: l10n.home, active: idx == 0,
                  onTap: () => context.go('/home')),
                _NavItem(icon: Icons.access_time_outlined, activeIcon: Icons.access_time_filled,
                  label: l10n.prayerTimes, active: idx == 1,
                  onTap: () => context.go('/prayer')),
                _NavItem(emoji: '📿', label: l10n.adhkar, active: idx == 2,
                  onTap: () => context.go('/adhkar')),
                _NavItem(icon: Icons.menu_book_outlined, activeIcon: Icons.menu_book_rounded,
                  label: l10n.quran, active: idx == 3,
                  onTap: () => context.go('/quran')),
                _NavItem(icon: Icons.check_circle_outline, activeIcon: Icons.check_circle,
                  label: l10n.habits, active: idx == 4,
                  onTap: () => context.go('/habits')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData? icon;
  final IconData? activeIcon;
  final String? emoji;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    this.icon, this.activeIcon, this.emoji,
    required this.label, required this.active, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.accentGlow : Colors.transparent,
          borderRadius: BorderRadius.circular(12)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (emoji != null)
            Text(emoji!,
              style: TextStyle(fontSize: 20,
                color: active ? null : null))
          else
            Icon(active ? activeIcon ?? icon : icon,
              color: active ? AppColors.accent : AppColors.textDim, size: 22),
          const SizedBox(height: 3),
          Text(label,
            style: TextStyle(
              color: active ? AppColors.accent : AppColors.textDim,
              fontSize: 9, fontWeight: active ? FontWeight.w600 : FontWeight.w400,
              letterSpacing: 0.3),
            overflow: TextOverflow.ellipsis),
        ]),
      ),
    );
  }
}
