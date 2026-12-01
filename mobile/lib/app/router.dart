import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../features/auth/presentation/auth_login_screen.dart';
import '../features/brew/presentation/dialin_screen.dart';
import '../features/brew/presentation/manual_input_screen.dart';
import '../features/brew/presentation/scan_screen.dart';
import '../features/brew/presentation/taste_screen.dart';
import '../features/brew/presentation/timer_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/passport/presentation/passport_screen.dart';
import '../features/story/presentation/story_screen.dart';
import 'theme.dart';

final appRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    GoRoute(path: '/login', builder: (_, __) => const AuthLoginScreen()),
    GoRoute(path: '/scan', builder: (_, __) => const ScanScreen()),
    GoRoute(path: '/manual', builder: (_, __) => const ManualInputScreen()),
    GoRoute(path: '/dialin', builder: (_, __) => const DialinScreen()),
    GoRoute(path: '/taste', builder: (_, __) => const TasteScreen()),
    GoRoute(path: '/story', builder: (_, __) => const StoryScreen()),
    ShellRoute(
      builder: (context, state, child) => _MainNavShell(
        location: state.uri.path,
        child: child,
      ),
      routes: [
        GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
        GoRoute(path: '/passport', builder: (_, __) => const PassportScreen()),
        GoRoute(path: '/timer', builder: (_, __) => const TimerScreen()),
      ],
    ),
  ],
);

class _MainNavShell extends StatelessWidget {
  final String location;
  final Widget child;
  const _MainNavShell({required this.location, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          child,
          Positioned(
            left: 20,
            right: 20,
            bottom: 18,
            child: Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 22),
              decoration: BoxDecoration(
                color: BrewTheme.cardSurface.withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _navIcon(context, '/home', LucideIcons.home),
                  _navIcon(context, '/passport', LucideIcons.map),
                  GestureDetector(
                    onTap: () => context.push('/scan'),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: BrewTheme.accentOrange,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        LucideIcons.plus,
                        color: Colors.black,
                        size: 22,
                      ),
                    ),
                  ),
                  _navIcon(context, '/timer', LucideIcons.timer),
                  IconButton(
                    onPressed: () => context.go('/login'),
                    icon: const Icon(
                      LucideIcons.user,
                      size: 20,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _navIcon(BuildContext context, String route, IconData icon) {
    final active = location == route;
    return IconButton(
      onPressed: () => context.go(route),
      icon: Icon(
        icon,
        size: 20,
        color: active ? BrewTheme.accentOrange : const Color(0xFF64748B),
      ),
    );
  }
}
