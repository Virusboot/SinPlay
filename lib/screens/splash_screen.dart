import 'dart:async';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'start_game_screen.dart';

/// Screen 1: Luxury Animated Splash Screen
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _scaleAnimation = Tween<double>(begin: 0.85, end: 1.05).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOutSine,
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.65, curve: Curves.easeIn),
      ),
    );

    _controller.repeat(reverse: true);

    // Auto-proceed after 2.4 seconds
    _timer = Timer(const Duration(milliseconds: 2400), _proceed);
  }

  void _proceed() {
    _timer?.cancel();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (_, __, ___) => const StartGameScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.night,
      body: GestureDetector(
        onTap: _proceed,
        child: NightBackground(
          child: SafeArea(
            child: Stack(
              children: <Widget>[
                // Center Logo & Branding
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      // Pulsing 3D Gold Logo
                      AnimatedBuilder(
                        animation: _controller,
                        builder: (context, _) {
                          return Transform.scale(
                            scale: _scaleAnimation.value,
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: AppColors.gold.withValues(alpha: 0.35 * _fadeAnimation.value),
                                    blurRadius: 40,
                                    spreadRadius: 10,
                                  ),
                                  BoxShadow(
                                    color: AppColors.crimson.withValues(alpha: 0.2 * _fadeAnimation.value),
                                    blurRadius: 60,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: const SinPlayLogo(height: 220),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 32),

                      // Title
                      Text(
                        'SINPLAY',
                        style: AppTheme.heading(36, color: Colors.white, weight: FontWeight.w900).copyWith(
                          letterSpacing: 6,
                          shadows: <Shadow>[
                            Shadow(
                              color: AppColors.gold.withValues(alpha: 0.6),
                              blurRadius: 18,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Tagline
                      Text(
                        'DARK FANTASY 18+ COUPLES GAME',
                        style: AppTheme.body(11, color: AppColors.goldSoft, weight: FontWeight.w600).copyWith(
                          letterSpacing: 2.5,
                        ),
                      ),
                    ],
                  ),
                ),

                // Bottom Loading Indicator & Tap to Continue
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 36,
                  child: Column(
                    children: <Widget>[
                      // Subtle gold loader line
                      ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: const SizedBox(
                          height: 3,
                          width: 140,
                          child: LinearProgressIndicator(
                            backgroundColor: Colors.white12,
                            valueColor: AlwaysStoppedAnimation<Color>(AppColors.gold),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Awakening Desires • Tap anywhere to start',
                        style: AppTheme.body(11, color: AppColors.textDim),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

