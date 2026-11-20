import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/settings_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/telegram_call_banner.dart';
import 'game_mode_screen.dart';
import 'jenga_game_screen.dart';
import 'online_entry_screen.dart';
import 'roleplay_game_screen.dart';
import 'setup_screen.dart';

enum GameCategory {
  truthAndDare,
  jenga,
  roleplay,
}

/// Screen 5: Game Category Select
/// 1. Truth & Dare
/// 2. Jenga (1 to 100 automatic numbers + sex position stickers)
/// 3. Roleplay (Character roles + escalating stories)
/// + Step 6: Telegram Video Call Bridge
class GameCategoryScreen extends StatelessWidget {
  const GameCategoryScreen({
    super.key,
    required this.gameMode,
  });

  final AppGameMode gameMode;

  bool get isLongDistance => gameMode == AppGameMode.longDistance;

  void _onCategorySelected(BuildContext context, GameCategory category) {
    final settings = context.read<SettingsController>();
    settings.tap();

    switch (category) {
      case GameCategory.truthAndDare:
        if (isLongDistance) {
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => const OnlineEntryScreen(),
            ),
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => const SetupScreen(),
            ),
          );
        }
        break;

      case GameCategory.jenga:
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => JengaGameScreen(isLongDistance: isLongDistance),
          ),
        );
        break;

      case GameCategory.roleplay:
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => RoleplayGameScreen(isLongDistance: isLongDistance),
          ),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final modeLabel = isLongDistance ? 'Long Distance Mode' : 'Together Mode';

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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.goldSoft, size: 20),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 4),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'GAME CATEGORY',
                              style: AppTheme.heading(16, color: Colors.white, weight: FontWeight.w800).copyWith(
                                letterSpacing: 1.5,
                              ),
                            ),
                            Text(
                              'Playing in $modeLabel',
                              style: AppTheme.body(11, color: AppColors.goldSoft),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (isLongDistance) const TelegramCallBanner(compact: true),
                  ],
                ),
              ),

              // Categories List
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                  physics: const BouncingScrollPhysics(),
                  children: <Widget>[
                    // Category 1: Truth & Dare
                    LuxuryImageCard(
                      imagePath: 'assets/images/category_truth_dare.png',
                      title: '1. Truth & Dare',
                      subtitle: 'Classic Erotic Cards & Dice',
                      description: 'Sensual dice rolls, 4 escalation levels from Whispers to Wild Taboo, intimate confessions, and secret couple challenges.',
                      badge: 'CLASSIC ROMANCE',
                      badgeColor: AppColors.gold,
                      icon: Icons.casino_rounded,
                      iconColor: AppColors.gold,
                      actionLabel: 'Play Truth & Dare',
                      onTap: () => _onCategorySelected(context, GameCategory.truthAndDare),
                    ),

                    const SizedBox(height: 18),

                    // Category 2: Jenga (1 to 100 Automatic Numbers & Sex Positions)
                    LuxuryImageCard(
                      imagePath: 'assets/images/category_jenga.png',
                      title: '2. Jenga (1 to 100)',
                      subtitle: 'Auto Number Roll & 100 Illustrated Positions',
                      description: 'Auto-draw a random block from 1 to 100! Reveals an illustrated sex position sticker, step-by-step couple challenge, and intimacy timer.',
                      badge: 'HOT & POPULAR 🔥',
                      badgeColor: AppColors.crimson,
                      icon: Icons.view_in_ar_rounded,
                      iconColor: AppColors.crimsonBright,
                      actionLabel: 'Draw Position Block',
                      onTap: () => _onCategorySelected(context, GameCategory.jenga),
                    ),

                    const SizedBox(height: 18),

                    // Category 3: Roleplay Stories
                    LuxuryImageCard(
                      imagePath: 'assets/images/category_roleplay.png',
                      title: '3. Roleplay Fantasies',
                      subtitle: 'Character Roles & Scripted Story Acts',
                      description: 'Choose your characters (Boss & Secretary, Doctor & Patient, Strangers). Perform escalating 4-act stories with romantic dialogue & action commands.',
                      badge: 'EROTIC FANTASY',
                      badgeColor: AppColors.violetGlow,
                      icon: Icons.theater_comedy_rounded,
                      iconColor: AppColors.violetGlow,
                      actionLabel: 'Enter Roleplay',
                      onTap: () => _onCategorySelected(context, GameCategory.roleplay),
                    ),

                    const SizedBox(height: 24),

                    // Step 6 Telegram Connect Bar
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

