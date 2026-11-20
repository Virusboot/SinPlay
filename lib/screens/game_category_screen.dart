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
                    _buildCategoryCard(
                      context,
                      category: GameCategory.truthAndDare,
                      title: '1. Truth & Dare',
                      subtitle: 'Classic Erotic Cards & Dice',
                      description: 'Dice rolls, 4 realms of intimacy, spicy confessions, sensual dares, soul tokens, and leveling from Whispers to Wild Taboo.',
                      badge: 'CLASSIC',
                      badgeColor: AppColors.gold,
                      icon: Icons.casino_rounded,
                      iconColor: AppColors.gold,
                      gradient: const LinearGradient(
                        colors: <Color>[Color(0xFF3B1238), Color(0xFF1B0A26)],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Category 2: Jenga (1 to 100 Automatic Numbers & Sex Positions)
                    _buildCategoryCard(
                      context,
                      category: GameCategory.jenga,
                      title: '2. Jenga (1 to 100)',
                      subtitle: 'Automatic Number Roll & 100 Poses',
                      description: 'Auto-draw a random block from 1 to 100! Reveals an illustrated sex position sticker, step-by-step couple challenge, and intimacy timer.',
                      badge: 'HOT & POPULAR 🔥',
                      badgeColor: AppColors.crimson,
                      icon: Icons.view_in_ar_rounded,
                      iconColor: AppColors.crimsonBright,
                      gradient: const LinearGradient(
                        colors: <Color>[Color(0xFF381023), Color(0xFF1D0825)],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Category 3: Roleplay Stories
                    _buildCategoryCard(
                      context,
                      category: GameCategory.roleplay,
                      title: '3. Roleplay Fantasies',
                      subtitle: 'Character Roles & Scripted Story Acts',
                      description: 'Choose your characters (Boss & Secretary, Doctor & Patient, Strangers). Perform escalating 4-act stories with romantic dialogue & action commands.',
                      badge: 'EROTIC FANTASY',
                      badgeColor: AppColors.violetGlow,
                      icon: Icons.theater_comedy_rounded,
                      iconColor: AppColors.violetGlow,
                      gradient: const LinearGradient(
                        colors: <Color>[Color(0xFF281140), Color(0xFF130926)],
                      ),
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

  Widget _buildCategoryCard(
    BuildContext context, {
    required GameCategory category,
    required String title,
    required String subtitle,
    required String description,
    required String badge,
    required Color badgeColor,
    required IconData icon,
    required Color iconColor,
    required LinearGradient gradient,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () => _onCategorySelected(context, category),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: badgeColor.withValues(alpha: 0.5),
            width: 1.4,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: iconColor.withValues(alpha: 0.4)),
                  ),
                  child: Icon(icon, color: iconColor, size: 26),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: badgeColor.withValues(alpha: 0.6)),
                  ),
                  child: Text(
                    badge,
                    style: TextStyle(
                      color: badgeColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: AppTheme.heading(18, color: Colors.white, weight: FontWeight.w800),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: AppTheme.body(12, color: AppColors.goldSoft, weight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: AppTheme.body(12, color: AppColors.textMuted, height: 1.4),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                Text(
                  'Launch Game',
                  style: TextStyle(
                    color: badgeColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.arrow_forward_rounded,
                  color: badgeColor,
                  size: 16,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

