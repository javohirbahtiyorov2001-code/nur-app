import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/app_provider.dart';
import 'package:nur_app/l10n/app_localizations.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionHeader('General'),
          _SettingsTile(
            icon: '🌍',
            title: l10n.language,
            trailing: _LanguagePicker(current: app.locale.languageCode),
          ),
          _SettingsTile(
            icon: '🔔',
            title: l10n.notifications,
            trailing: Switch(
              value: app.notificationsEnabled,
              onChanged: (v) => app.setNotifications(v),
              activeColor: AppColors.accent,
            ),
          ),

          const SizedBox(height: 16),
          _SectionHeader('Prayer'),
          _SettingsTile(
            icon: '🧮',
            title: l10n.calcMethod,
            trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted),
            onTap: () => _showCalcMethodDialog(context),
          ),

          const SizedBox(height: 16),
          _SectionHeader('App'),
          _SettingsTile(
            icon: 'ℹ️',
            title: l10n.about,
            trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted),
            onTap: () => _showAbout(context),
          ),

          const SizedBox(height: 32),
          Center(
            child: Column(
              children: [
                const Text('☪️', style: TextStyle(fontSize: 32)),
                const SizedBox(height: 8),
                Text('NUR', style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.accent, letterSpacing: 4,
                )),
                const SizedBox(height: 4),
                Text('Version 1.0.0', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showCalcMethodDialog(BuildContext context) {
    final methods = [
      ('muslim_world_league', 'Muslim World League'),
      ('karachi', 'University of Islamic Sciences, Karachi'),
      ('north_america', 'Islamic Society of North America'),
      ('egyptian', 'Egyptian General Authority'),
      ('kuwait', 'Kuwait'),
      ('qatar', 'Qatar'),
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Calculation Method',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            ...methods.map((m) => ListTile(
              title: Text(m.$2),
              onTap: () => Navigator.pop(context),
            )),
          ],
        ),
      ),
    );
  }

  void _showAbout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('NUR'),
        content: const Text(
          'NUR is an AI-powered spiritual companion for Muslims.\n\n'
          'Built with authentic Islamic content from Quran, Sahih Bukhari, Sahih Muslim, '
          'Riyadh as-Salihin, and Hisnul Muslim.\n\n'
          'Version 1.0.0',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: AppColors.accent)),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8, top: 8),
      child: Text(title,
        style: const TextStyle(
          color: AppColors.accent,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 1,
        )),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final String icon, title;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon, required this.title,
    this.trailing, this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Text(icon, style: const TextStyle(fontSize: 22)),
        title: Text(title),
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }
}

class _LanguagePicker extends StatelessWidget {
  final String current;
  const _LanguagePicker({required this.current});

  @override
  Widget build(BuildContext context) {
    return DropdownButton<String>(
      value: current,
      dropdownColor: AppColors.surface,
      underline: const SizedBox(),
      style: const TextStyle(color: AppColors.textPrimary),
      items: const [
        DropdownMenuItem(value: 'en', child: Text('English')),
        DropdownMenuItem(value: 'ar', child: Text('العربية')),
        DropdownMenuItem(value: 'ru', child: Text('Русский')),
      ],
      onChanged: (lang) {
        if (lang != null) {
          context.read<AppProvider>().setLocale(lang);
        }
      },
    );
  }
}
