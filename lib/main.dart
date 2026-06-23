import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:nur_app/l10n/app_localizations.dart';
import 'core/theme/app_theme.dart';
import 'core/services/app_provider.dart';
import 'core/services/notification_service.dart';
import 'features/prayer/data/prayer_provider.dart';
import 'features/adhkar/data/adhkar_provider.dart';
import 'features/habits/data/habits_provider.dart';
import 'features/quran/data/quran_provider.dart';
import 'app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  await NotificationService.init();
  runApp(const NurApp());
}

class NurApp extends StatelessWidget {
  const NurApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider()..load()),
        ChangeNotifierProvider(create: (_) => PrayerProvider()..loadPrayerTimes()),
        ChangeNotifierProvider(create: (_) => AdhkarProvider()..load()),
        ChangeNotifierProvider(create: (_) => HabitsProvider()..load()),
        ChangeNotifierProvider(create: (_) => QuranProvider()..load()),
      ],
      child: Consumer<AppProvider>(
        builder: (context, app, _) => MaterialApp.router(
          title: 'NUR',
          theme: AppTheme.dark,
          routerConfig: AppRouter.router(app.onboarded),
          locale: app.locale,
          supportedLocales: const [
            Locale('en'),
            Locale('ar'),
            Locale('ru'),
          ],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          debugShowCheckedModeBanner: false,
        ),
      ),
    );
  }
}
