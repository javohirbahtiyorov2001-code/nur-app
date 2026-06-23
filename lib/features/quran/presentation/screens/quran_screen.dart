import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/quran_provider.dart';
import 'package:nur_app/l10n/app_localizations.dart';
import 'surah_detail_screen.dart';

class QuranScreen extends StatelessWidget {
  const QuranScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final quran = context.watch<QuranProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.quran)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: quran.search,
              decoration: InputDecoration(
                hintText: l10n.search,
                prefixIcon: const Icon(Icons.search, color: AppColors.textMuted),
              ),
            ),
          ),

          // Last read banner
          if (quran.lastSurahId != null)
            _LastReadBanner(surahId: quran.lastSurahId!, surahs: quran.surahs),

          Expanded(
            child: quran.loading
                ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: quran.surahs.length,
                    itemBuilder: (_, i) {
                      final s = quran.surahs[i];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                        leading: Container(
                          width: 44, height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text('${s.id}',
                              style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700)),
                          ),
                        ),
                        title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                        subtitle: Text('${s.type} • ${s.verses} verses',
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                        trailing: Text(s.nameAr,
                          style: const TextStyle(color: AppColors.accent, fontSize: 18)),
                        onTap: () => Navigator.push(context, MaterialPageRoute(
                          builder: (_) => SurahDetailScreen(surah: s),
                        )),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _LastReadBanner extends StatelessWidget {
  final int surahId;
  final List<Surah> surahs;
  const _LastReadBanner({required this.surahId, required this.surahs});

  @override
  Widget build(BuildContext context) {
    final surah = surahs.where((s) => s.id == surahId).firstOrNull;
    if (surah == null) return const SizedBox();

    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(
        builder: (_) => SurahDetailScreen(surah: surah),
      )),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.accent.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.accent.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.bookmark, color: AppColors.accent, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Continue reading', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                Text(surah.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            )),
            const Icon(Icons.arrow_forward_ios, color: AppColors.accent, size: 14),
          ],
        ),
      ),
    );
  }
}
