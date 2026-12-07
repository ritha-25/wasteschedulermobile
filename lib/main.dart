import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'features/auth/data/auth_providers.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/theme_provider.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/auth/presentation/register_screen.dart';
import 'features/home/presentation/billing_screen.dart';
import 'features/home/presentation/concessionaire_screen.dart';
import 'features/home/presentation/home_screen.dart';
import 'features/home/presentation/profile_screen.dart';
import 'features/home/presentation/report_screen.dart';
import 'features/home/presentation/sacks_screen.dart';
import 'features/onboarding/presentation/onboarding_screen.dart';
import 'features/scheduler/presentation/schedule_screen.dart';
import 'features/scheduler/presentation/zone_schedule_screen.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await loadSavedTheme();
  runApp(const ProviderScope(child: EcoPickApp()));
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(authStateProvider, (_, _) => refresh.value++);
  ref.listen(currentAppUserProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final auth = ref.read(authStateProvider);
      if (auth.isLoading) return null;

      if (auth.value == null) {
        return location == '/login' || location == '/register' ? null : '/login';
      }
      if (location == '/register') return null;

      final user = ref.read(currentAppUserProvider);
      if (user.isLoading || user.value == null) return null;

      if (!user.value!.onboardingComplete) {
        return location == '/onboarding' ? null : '/onboarding';
      }
      if (location == '/splash' || location == '/login' || location == '/onboarding') {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, _) => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      ),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
      GoRoute(path: '/report', builder: (_, _) => const ReportScreen()),
      GoRoute(path: '/sacks', builder: (_, _) => const SacksScreen()),
      GoRoute(path: '/billing', builder: (_, _) => const BillingScreen()),
      GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
      GoRoute(
        path: '/concessionaire',
        builder: (_, _) => const ConcessionaireScreen(),
      ),
      GoRoute(path: '/schedule', builder: (_, _) => const ZoneScheduleScreen()),
      GoRoute(path: '/weekly', builder: (_, _) => const ScheduleScreen()),
    ],
  );
});

class EcoPickApp extends ConsumerWidget {
  const EcoPickApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = ref.watch(themeProvider);
    return KeyedSubtree(
      key: ValueKey(dark),
      child: MaterialApp.router(
        title: 'EcoPick Rwanda',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: const Color(0xFF15803D),
          brightness: dark ? Brightness.dark : Brightness.light,
          useMaterial3: true,
          scaffoldBackgroundColor: AppColors.surface,
        ),
        routerConfig: ref.watch(routerProvider),
      ),
    );
  }
}
