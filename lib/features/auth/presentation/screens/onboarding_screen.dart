import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/app_provider.dart';
import 'package:nur_app/l10n/app_localizations.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  final _pages = [
    _OnboardPage(emoji: '🌙', titleKey: 'onboarding1Title', descKey: 'onboarding1Desc'),
    _OnboardPage(emoji: '🕌', titleKey: 'onboarding2Title', descKey: 'onboarding2Desc'),
    _OnboardPage(emoji: '📿', titleKey: 'onboarding3Title', descKey: 'onboarding3Desc'),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isLast = _page == _pages.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (i) => setState(() => _page = i),
                itemCount: _pages.length,
                itemBuilder: (_, i) => _OnboardPageWidget(page: _pages[i]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  SmoothPageIndicator(
                    controller: _controller,
                    count: _pages.length,
                    effect: const WormEffect(
                      dotColor: AppColors.surfaceLight,
                      activeDotColor: AppColors.accent,
                      dotHeight: 8, dotWidth: 8,
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () async {
                      if (isLast) {
                        await context.read<AppProvider>().completeOnboarding();
                        if (context.mounted) context.go('/auth');
                      } else {
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                    child: Text(isLast ? l10n.getStarted : l10n.next),
                  ),
                  if (!isLast) ...[
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () async {
                        await context.read<AppProvider>().completeOnboarding();
                        if (context.mounted) context.go('/auth');
                      },
                      child: Text(l10n.skip, style: const TextStyle(color: AppColors.textMuted)),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardPage {
  final String emoji, titleKey, descKey;
  const _OnboardPage({required this.emoji, required this.titleKey, required this.descKey});
}

class _OnboardPageWidget extends StatelessWidget {
  final _OnboardPage page;
  const _OnboardPageWidget({required this.page});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String title = '';
    String desc = '';
    switch (page.titleKey) {
      case 'onboarding1Title': title = l10n.onboarding1Title; desc = l10n.onboarding1Desc;
      case 'onboarding2Title': title = l10n.onboarding2Title; desc = l10n.onboarding2Desc;
      case 'onboarding3Title': title = l10n.onboarding3Title; desc = l10n.onboarding3Desc;
    }

    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(page.emoji, style: const TextStyle(fontSize: 80)),
          const SizedBox(height: 40),
          Text(
            title,
            style: Theme.of(context).textTheme.displayMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            desc,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
