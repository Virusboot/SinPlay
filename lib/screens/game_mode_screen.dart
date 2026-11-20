import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/settings_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/telegram_call_banner.dart';
import 'game_category_screen.dart';

enum AppGameMode {
  together,
  longDistance,
  unknown,
}

/// Screen 4: Game Mode Select
/// 1. Together (Local couple on single phone)
/// 2. Long Distance (Remote couples)
/// 3. Unknown (Coming Soon)
class GameModeSelectScreen extends StatelessWidget {
  const GameModeSelectScreen({super.key});

  void _selectMode(BuildContext context, AppGameMode mode) {
    final settings = context.read<SettingsController>();
    settings.tap();

    if (mode == AppGameMode.unknown) {
      _showUnknownComingSoonDialog(context);
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => GameCategoryScreen(gameMode: mode),
      ),
    );
  }

  void _showUnknownComingSoonDialog(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.panelElevated,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(
              top: BorderSide(color: AppColors.gold, width: 1.5),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.crimson.withValues(alpha: 0.15),
                  border: Border.all(color: AppColors.crimson, width: 1.5),
                ),
                child: const Icon(
                  Icons.masks_rounded,
                  color: AppColors.crimsonBright,
                  size: 40,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'UNKNOWN PLAYER • COMING SOON',
                style: AppTheme.heading(18, color: Colors.white, weight: FontWeight.w800).copyWith(
                  letterSpacing: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Play with an anonymous partner worldwide under the Masquerade Pact with mutual privacy and encrypted live video call rooms.',
                style: AppTheme.body(13, color: AppColors.textMuted, height: 1.5),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              const TelegramCallBanner(),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: GlowButton(
                  label: 'Got It',
                  secondary: true,
                  onTap: () => Navigator.pop(ctx),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.night,
      body: NightBackground(
        child: SafeArea(
          child: Column(
            children: <Widget>[
              // Top Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(
                  children: <Widget>[
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.goldSoft, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'SELECT GAME MODE',
                          style: AppTheme.heading(16, color: Colors.white, weight: FontWeight.w800).copyWith(
                            letterSpacing: 1.5,
                          ),
                        ),
                        Text(
                          'Step 4 of 6 • How are you playing tonight?',
                          style: AppTheme.body(11, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Mode Cards List
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  physics: const BouncingScrollPhysics(),
                  children: <Widget>[
                    // Mode 1: Together (Intimate Couple Image)
                    LuxuryImageCard(
                      imagePath: 'assets/images/mode_together.png',
                      title: '1. Together',
                      subtitle: 'Couples in the Same Room',
                      description: 'Pass & play on a single phone. Physical intimacy, gentle whispers, touch, dares, and passionate dice rolls.',
                      badge: 'MOST POPULAR',
                      badgeColor: AppColors.gold,
                      icon: Icons.favorite_rounded,
                      iconColor: AppColors.crimson,
                      actionLabel: 'Play Together',
                      onTap: () => _selectMode(context, AppGameMode.together),
                    ),

                    const SizedBox(height: 18),

                    // Mode 2: Long Distance (Video Call Lovers Image)
                    LuxuryImageCard(
                      imagePath: 'assets/images/mode_long_distance.png',
                      title: '2. Long Distance',
                      subtitle: 'Couples in Different Cities / Remote',
                      description: 'Sync your game live across two phones using a private room code. Integrated with Telegram Video Call so you see and hear each other!',
                      badge: 'VIDEO CALL SYNCED',
                      badgeColor: const Color(0xFF229ED9),
                      icon: Icons.public_rounded,
                      iconColor: const Color(0xFF229ED9),
                      actionLabel: 'Connect Remote',
                      onTap: () => _selectMode(context, AppGameMode.longDistance),
                    ),

                    const SizedBox(height: 18),

                    // Mode 3: Unknown (Venetian Masquerade Image)
                    LuxuryImageCard(
                      imagePath: 'assets/images/mode_unknown.png',
                      title: '3. Unknown Player',
                      subtitle: 'Anonymous Matchmaking',
                      description: 'Match anonymously with a mystery player online under the masquerade pact with Telegram video call verification.',
                      badge: 'COMING SOON',
                      badgeColor: AppColors.textMuted,
                      icon: Icons.masks_rounded,
                      iconColor: AppColors.goldSoft,
                      actionLabel: 'Learn More',
                      isComingSoon: true,
                      onTap: () => _selectMode(context, AppGameMode.unknown),
                    ),

                    const SizedBox(height: 24),

                    // Telegram Banner at bottom
                    const TelegramCallBanner(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

}

