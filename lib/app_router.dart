
import 'package:go_router/go_router.dart';
import 'features/auth/presentation/screens/onboarding_screen.dart';
import 'features/auth/presentation/screens/auth_screen.dart';
import 'features/dashboard/presentation/screens/home_shell.dart';
import 'features/dashboard/presentation/screens/dashboard_screen.dart';
import 'features/prayer/presentation/screens/prayer_screen.dart';
import 'features/adhkar/presentation/screens/adhkar_screen.dart';
import 'features/quran/presentation/screens/quran_screen.dart';
import 'features/habits/presentation/screens/habits_screen.dart';
import 'features/settings/presentation/screens/settings_screen.dart';

class AppRouter {
  static GoRouter router(bool onboarded) => GoRouter(
    initialLocation: onboarded ? '/home' : '/onboarding',
    routes: [
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: '/auth', builder: (_, __) => const AuthScreen()),
      ShellRoute(
        builder: (context, state, child) => HomeShell(child: child),
        routes: [
          GoRoute(path: '/home', builder: (_, __) => const DashboardScreen()),
          GoRoute(path: '/prayer', builder: (_, __) => const PrayerScreen()),
          GoRoute(path: '/adhkar', builder: (_, __) => const AdhkarScreen()),
          GoRoute(path: '/quran', builder: (_, __) => const QuranScreen()),
          GoRoute(path: '/habits', builder: (_, __) => const HabitsScreen()),
          GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
        ],
      ),
    ],
  );
}
