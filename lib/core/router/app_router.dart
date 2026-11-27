import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kali_app/widgets/kali_bottom_nav.dart';
// Feature screens
import 'package:kali_app/features/home/presentation/home_screen.dart';
import 'package:kali_app/features/log/presentation/log_screen.dart';
import 'package:kali_app/features/coach/presentation/coach_screen.dart';
import 'package:kali_app/features/profile/presentation/profile_screen.dart';
import 'package:kali_app/features/onboarding/presentation/onboarding_screen.dart';
import 'package:kali_app/features/market_lens/presentation/market_lens_screen.dart';
import 'package:kali_app/features/fridge_scan/presentation/fridge_scan_screen.dart';
import 'package:kali_app/features/paywall/presentation/paywall_screen.dart';
import 'package:kali_app/features/weekly_banking/presentation/weekly_banking_screen.dart';
import 'package:kali_app/features/journal/presentation/add_meal_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/onboarding',
  routes: [
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/paywall',
      builder: (context, state) => const PaywallScreen(),
    ),
    GoRoute(
      path: '/weekly-banking',
      builder: (context, state) => const WeeklyBankingScreen(),
    ),
    GoRoute(
      path: '/journal/add',
      parentNavigatorKey: _rootNavigatorKey, // Full screen modal
      builder: (context, state) {
        final slot = state.extra as String?;
        return AddMealScreen(initialSlot: slot);
      },
    ),
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) {
        return Scaffold(
          body: child,
          bottomNavigationBar: KaliBottomNav(
            selectedIndex: _calculateSelectedIndex(state.matchedLocation), // Use matchedLocation
            onItemTapped: (index) => _onItemTapped(index, context),
          ),
        );
      },
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, state) => const HomeScreen(),
          routes: [
             GoRoute(
              path: 'fridge',
              builder: (context, state) => const FridgeScanScreen(),
            ),
             GoRoute(
              path: 'market-lens',
              builder: (context, state) => const MarketLensScreen(),
            ),
          ]
        ),
        GoRoute(
          path: '/log',
          builder: (context, state) => const LogScreen(),
        ),
        GoRoute(
          path: '/coach',
          builder: (context, state) => const CoachScreen(),
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfileScreen(),
        ),
      ],
    ),
  ],
);

int _calculateSelectedIndex(String location) {
  if (location.startsWith('/home')) return 0;
  if (location.startsWith('/log')) return 1;
  if (location.startsWith('/coach')) return 2;
  if (location.startsWith('/profile')) return 3;
  return 0;
}

void _onItemTapped(int index, BuildContext context) {
  switch (index) {
    case 0:
      context.go('/home');
      break;
    case 1:
      context.go('/log');
      break;
    case 2:
      context.go('/coach');
      break;
    case 3:
      context.go('/profile');
      break;
  }
}
