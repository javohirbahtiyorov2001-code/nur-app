import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/quran_provider.dart';

class SurahDetailScreen extends StatefulWidget {
  final Surah surah;
  const SurahDetailScreen({super.key, required this.surah});

  @override
  State<SurahDetailScreen> createState() => _SurahDetailScreenState();
}

class _SurahDetailScreenState extends State<SurahDetailScreen> {
  bool _showTransliteration = false;

  // Placeholder verses for Al-Fatiha (full) and first verse for others
  List<Map<String, String>> get _verses {
    if (widget.surah.id == 1) {
      return [
        {
          'arabic': 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
          'transliteration': 'Bismillahi r-rahmani r-rahim',
          'translation': 'In the name of Allah, the Entirely Merciful, the Especially Merciful.',
        },
        {
          'arabic': 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
          'transliteration': "Al-hamdu lillahi rabbi l-'alamin",
          'translation': '[All] praise is [due] to Allah, Lord of the worlds -',
        },
        {
          'arabic': 'الرَّحْمَٰنِ الرَّحِيمِ',
          'transliteration': 'Ar-rahmani r-rahim',
          'translation': 'The Entirely Merciful, the Especially Merciful,',
        },
        {
          'arabic': 'مَالِكِ يَوْمِ الدِّينِ',
          'transliteration': 'Maliki yawmi d-din',
          'translation': 'Sovereign of the Day of Recompense.',
        },
        {
          'arabic': 'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ',
          'transliteration': "Iyyaka na'budu wa-iyyaka nasta'in",
          'translation': 'It is You we worship and You we ask for help.',
        },
        {
          'arabic': 'اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ',
          'transliteration': "Ihdinas-sirata l-mustaqim",
          'translation': 'Guide us to the straight path -',
        },
        {
          'arabic': 'صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ',
          'transliteration': "Sirata l-ladhina an'amta 'alayhim ghayri l-maghdubi 'alayhim wa-la d-dallin",
          'translation': 'The path of those upon whom You have bestowed favor, not of those who have evoked [Your] anger or of those who are astray.',
        },
      ];
    }
    if (widget.surah.id == 112) {
      return [
        {'arabic': 'قُلْ هُوَ اللَّهُ أَحَدٌ', 'transliteration': 'Qul huwa Allahu ahad', 'translation': 'Say, "He is Allah, [who is] One,'},
        {'arabic': 'اللَّهُ الصَّمَدُ', 'transliteration': 'Allahu s-samad', 'translation': 'Allah, the Eternal Refuge.'},
        {'arabic': 'لَمْ يَلِدْ وَلَمْ يُولَدْ', 'transliteration': 'Lam yalid wa-lam yulad', 'translation': 'He neither begets nor is born,'},
        {'arabic': 'وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ', 'transliteration': 'Wa-lam yakun lahu kufuwan ahad', 'translation': 'Nor is there to Him any equivalent."'},
      ];
    }
    // Generic placeholder for other surahs
    return List.generate(
      widget.surah.verses.clamp(1, 10),
      (i) => {
        'arabic': 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
        'transliteration': 'Bismillahi r-rahmani r-rahim',
        'translation': 'Verse ${i + 1} of ${widget.surah.name}. Full content available with Quran API integration.',
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(widget.surah.name),
            Text(widget.surah.nameAr,
              style: const TextStyle(color: AppColors.accent, fontSize: 14)),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(_showTransliteration ? Icons.text_fields : Icons.translate),
            onPressed: () => setState(() => _showTransliteration = !_showTransliteration),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _verses.length + 1,
        itemBuilder: (_, i) {
          if (i == 0) {
            return Container(
              padding: const EdgeInsets.all(20),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryLight],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Text(widget.surah.nameAr,
                    style: const TextStyle(fontSize: 28, color: AppColors.textPrimary)),
                  const SizedBox(height: 4),
                  Text('${widget.surah.meaning} • ${widget.surah.type} • ${widget.surah.verses} verses',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  if (widget.surah.id != 9) ...[
                    const SizedBox(height: 16),
                    const Text('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                      style: TextStyle(color: AppColors.accent, fontSize: 16)),
                  ],
                ],
              ),
            );
          }

          final verse = _verses[i - 1];
          return _VerseCard(
            number: i,
            verse: verse,
            showTranslit: _showTransliteration,
            onSave: () => context.read<QuranProvider>().saveProgress(widget.surah.id, i - 1),
          );
        },
      ),
    );
  }
}

class _VerseCard extends StatelessWidget {
  final int number;
  final Map<String, String> verse;
  final bool showTranslit;
  final VoidCallback onSave;

  const _VerseCard({
    required this.number, required this.verse,
    required this.showTranslit, required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: verse['arabic'] ?? ''));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Copied'), duration: Duration(seconds: 1)),
                      );
                    },
                    child: const Icon(Icons.copy_outlined, size: 18, color: AppColors.textMuted),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: onSave,
                    child: const Icon(Icons.bookmark_outline, size: 18, color: AppColors.textMuted),
                  ),
                ],
              ),
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text('$number',
                    style: const TextStyle(color: AppColors.accent, fontSize: 12,
                        fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            verse['arabic'] ?? '',
            style: const TextStyle(fontSize: 22, height: 1.8, color: AppColors.textPrimary),
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
          ),
          if (showTranslit) ...[
            const SizedBox(height: 8),
            Text(verse['transliteration'] ?? '',
              style: const TextStyle(color: AppColors.accent, fontSize: 13,
                  fontStyle: FontStyle.italic),
              textAlign: TextAlign.right,
            ),
          ],
          const SizedBox(height: 8),
          Text(
            verse['translation'] ?? '',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.5),
            textAlign: TextAlign.left,
            textDirection: TextDirection.ltr,
          ),
        ],
      ),
    );
  }
}
