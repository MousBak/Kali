// ========================
// KALI — Router Configuration (go_router)
// ========================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../theme/kali_theme.dart';
import '../../features/onboarding/screens/onboarding_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/journal/presentation/add_meal_screen.dart';
import '../../features/journal/screens/day_log_screen.dart';
import '../../features/market_lens/screens/market_lens_screen.dart';
import '../../features/coach/screens/coach_screen.dart';
import '../../features/fridge/screens/fridge_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/auth/screens/login_screen.dart';

// Provider pour le Dual Mode
final dualModeProvider = StateProvider<DualMode>((ref) => DualMode.light);

// Provider pour le Router
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/onboarding',
    routes: [
      // ── Auth ──
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      
      // ── Onboarding ──
      GoRoute(path: '/onboarding', builder: (context, state) => const OnboardingScreen()),
      
      // ── Shell avec Bottom Nav ──
      ShellRoute(
        builder: (context, state, child) => KaliShell(child: child),
        routes: [
          GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
          GoRoute(path: '/journal', builder: (context, state) => const DayLogScreen()),
          GoRoute(path: '/market-lens', builder: (context, state) => const MarketLensScreen()),
          GoRoute(path: '/coach', builder: (context, state) => const CoachScreen()),
          GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
        ],
      ),
      
      // ── Modale / Push ──
      GoRoute(
        path: '/journal/add',
        builder: (context, state) {
          final slot = state.extra as String?;
          return AddMealScreen(initialSlot: slot);
        }
      ),
      // Keep legacy route as alias
      GoRoute(path: '/add-meal', builder: (context, state) => const AddMealScreen()),
      GoRoute(path: '/fridge', builder: (context, state) => const FridgeScreen()),
    ],
  );
});

/// Shell avec Bottom Navigation Bar
class KaliShell extends ConsumerWidget {
  final Widget child;
  const KaliShell({super.key, required this.child});

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    if (location == '/') return 0;
    if (location.startsWith('/journal')) return 1;
    if (location.startsWith('/market-lens')) return 2;
    if (location.startsWith('/coach')) return 3;
    if (location.startsWith('/profile')) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(dualModeProvider);
    final selectedIndex = _calculateSelectedIndex(context);

    return Scaffold(
      body: child,
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/journal/add'),
        backgroundColor: KaliColors.primary(mode),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          switch (index) {
            case 0: context.go('/');
            case 1: context.go('/journal');
            case 2: context.go('/market-lens');
            case 3: context.go('/coach');
            case 4: context.go('/profile');
          }
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: KaliColors.primary(mode)),
            label: 'Accueil',
          ),
          NavigationDestination(
            icon: const Icon(Icons.restaurant_menu_outlined),
            selectedIcon: Icon(Icons.restaurant_menu, color: KaliColors.primary(mode)),
            label: 'Journal',
          ),
          const NavigationDestination(
            icon: Icon(Icons.camera_alt_outlined),
            label: 'Scan',
          ),
          NavigationDestination(
            icon: const Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome, color: KaliColors.primary(mode)),
            label: 'Coach',
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: KaliColors.primary(mode)),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
