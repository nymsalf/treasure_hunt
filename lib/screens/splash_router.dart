import 'package:flutter/material.dart';

import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'menu_screen.dart';
import 'onboarding_screen.dart';

class SplashRouter extends StatefulWidget {
  const SplashRouter({super.key});

  @override
  State<SplashRouter> createState() => _SplashRouterState();
}

class _SplashRouterState extends State<SplashRouter> {
  @override
  void initState() {
    super.initState();
    _checkRoute();
  }

  Future<void> _checkRoute() async {
    final results = await Future.wait<dynamic>([
      StorageService.hasPlayerProfile(),
      Future<void>.delayed(const Duration(milliseconds: 1600)),
    ]);
    final hasProfile = results[0] as bool;
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      fadeRoute(hasProfile ? const MenuScreen() : const OnboardingScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBrown,
      body: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 1200),
          curve: Curves.easeOutBack,
          builder: (context, t, _) {
            return Opacity(
              opacity: t.clamp(0.0, 1.0),
              child: Transform.scale(
                scale: 0.6 + 0.4 * t,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.explore, size: 96, color: AppColors.gold),
                    const SizedBox(height: 16),
                    const Text(
                      'JUMANJI',
                      style: TextStyle(
                        fontFamily: 'Cinzel',
                        fontFamilyFallback: ['Georgia', 'Cambria', 'serif'],
                        fontSize: 40,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 6,
                        color: AppColors.sand,
                      ),
                    ),
                    const Text(
                      'TREASURE HUNT',
                      style: TextStyle(
                        fontSize: 15,
                        letterSpacing: 5,
                        color: AppColors.gold,
                      ),
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: 180,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 1500),
                          builder: (_, v, __) => LinearProgressIndicator(
                            value: v,
                            minHeight: 8,
                            color: AppColors.gold,
                            backgroundColor: AppColors.midBrown,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
