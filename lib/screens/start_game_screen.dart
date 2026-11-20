import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/settings_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'age_gate_screen.dart';
import 'custom_cards_screen.dart';
import 'game_mode_screen.dart';
import 'limits_screen.dart';
import 'settings_screen.dart';

/// Screen 2: Start The Game Welcome Landing Screen
class StartGameScreen extends StatelessWidget {
  const StartGameScreen({super.key});

  void _onStartPressed(BuildContext context) {
    final settings = context.read<SettingsController>();
    if (!settings.ageConfirmed) {
      // Step 3: 18+ Verification required
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => AgeGateScreen(
            onPassed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => const GameModeSelectScreen(),
                ),
              );
            },
          ),
        ),
      );
    } else {
      // Step 4: Game Mode Select
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const GameModeSelectScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();

    return Scaffold(
      backgroundColor: AppColors.night,
      body: NightBackground(
        child: SafeArea(
          child: Column(
            children: <Widget>[
              // Top Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    const SinPlayLogo(height: 48),
                    Row(
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.panelElevated,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
                          ),
                          child: Row(
                            children: <Widget>[
                              const Icon(Icons.stars_rounded, color: AppColors.gold, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                'EDITION 1.0',
                                style: AppTheme.heading(10, color: AppColors.goldSoft),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(
                            Icons.settings_outlined,
                            color: AppColors.goldSoft,
                            size: 22,
                          ),
                          tooltip: 'Settings',
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Main Body Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: <Widget>[
                      // Hero Graphic Card with Cinematic Background
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: AppColors.gold.withValues(alpha: 0.55),
                            width: 1.5,
                          ),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: AppColors.crimson.withValues(alpha: 0.25),
                              blurRadius: 36,
                              offset: const Offset(0, 10),
                            ),
                            BoxShadow(
                              color: AppColors.gold.withValues(alpha: 0.12),
                              blurRadius: 24,
                              offset: const Offset(0, -2),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(28),
                          child: Stack(
                            children: <Widget>[
                              // 1. Background Image
                              Positioned.fill(
                                child: Image.asset(
                                  'assets/images/mode_together.png',
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const SizedBox(),
                                ),
                              ),

                              // 2. Multi-stop Cinematic Overlay
                              Positioned.fill(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      stops: const <double>[0.0, 0.45, 0.85, 1.0],
                                      colors: <Color>[
                                        Colors.black.withValues(alpha: 0.45),
                                        const Color(0xFF1B0826).withValues(alpha: 0.82),
                                        const Color(0xFF0F0418).withValues(alpha: 0.96),
                                        const Color(0xFF08060E),
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                              // 3. Card Content
                              Padding(
                                padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
                                child: Column(
                                  children: <Widget>[
                                    // Prominent Big Golden Logo
                                    Container(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        boxShadow: <BoxShadow>[
                                          BoxShadow(
                                            color: AppColors.gold.withValues(alpha: 0.45),
                                            blurRadius: 32,
                                            spreadRadius: 4,
                                          ),
                                        ],
                                      ),
                                      child: const SinPlayLogo(height: 120),
                                    ),
                                    const SizedBox(height: 18),
                                    Text(
                                      'IGNITE YOUR DESIRES',
                                      style: AppTheme.displayHeading(26, color: Colors.white, weight: FontWeight.w800).copyWith(
                                        letterSpacing: 2.0,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'The luxury dark fantasy couples game of erotic truth, daring challenges, 100-block intimacy jenga, and forbidden roleplay stories.',
                                      style: AppTheme.body(13, color: AppColors.textMuted, height: 1.45),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 20),

                                    // 4 Pillars Pills
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      alignment: WrapAlignment.center,
                                      children: <Widget>[
                                        _buildFeatureBadge(Icons.auto_stories_rounded, 'Truth & Dare'),
                                        _buildFeatureBadge(Icons.view_in_ar_rounded, '100 Jenga Poses'),
                                        _buildFeatureBadge(Icons.masks_rounded, 'Roleplay Stories'),
                                        _buildFeatureBadge(Icons.video_call_rounded, 'Telegram Calls'),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Step 2 Core Button: START THE GAME
                      GlowButton(
                        label: 'START THE GAME',
                        icon: Icons.play_arrow_rounded,
                        onTap: () => _onStartPressed(context),
                      ),

                      const SizedBox(height: 14),

                      // Quick Settings & Customization
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: GlowButton(
                              label: 'Limits & Vetoes',
                              icon: Icons.shield_outlined,
                              secondary: true,
                              compact: true,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(builder: (_) => const LimitsScreen()),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GlowButton(
                              label: 'Custom Cards',
                              icon: Icons.edit_note_rounded,
                              secondary: true,
                              compact: true,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(builder: (_) => const CustomCardsScreen()),
                                );
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Discreet Privacy / PIN Protection Notice
                      GlassPanel(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        child: Row(
                          children: <Widget>[
                            Icon(
                              settings.hasPin ? Icons.lock_rounded : Icons.lock_open_rounded,
                              color: settings.hasPin ? AppColors.gold : AppColors.textDim,
                              size: 18,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                settings.hasPin
                                    ? 'Discreet PIN Lock Active • Auto-locks on exit'
                                    : 'Set a secret PIN in Settings to lock SinPlay from prying eyes',
                                style: AppTheme.body(11, color: AppColors.textMuted),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureBadge(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.panelElevated.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, color: AppColors.goldSoft, size: 14),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Colors.white70, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

