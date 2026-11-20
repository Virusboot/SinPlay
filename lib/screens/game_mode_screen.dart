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
                    // Mode 1: Together
                    _buildModeCard(
                      context,
                      mode: AppGameMode.together,
                      title: '1. Together',
                      subtitle: 'Couples in the Same Room',
                      description: 'Pass & play on a single phone. Physical intimacy, gentle whispers, touch, dares, and passionate dice rolls.',
                      badge: 'MOST POPULAR',
                      badgeColor: AppColors.gold,
                      icon: Icons.favorite_rounded,
                      iconColor: AppColors.crimson,
                      gradient: const LinearGradient(
                        colors: <Color>[Color(0xFF38122B), Color(0xFF1B0B24)],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Mode 2: Long Distance
                    _buildModeCard(
                      context,
                      mode: AppGameMode.longDistance,
                      title: '2. Long Distance',
                      subtitle: 'Couples in Different Cities / Remote',
                      description: 'Sync your game live across two phones using a private room code. Integrated with Telegram Video Call so you see and hear each other!',
                      badge: 'VIDEO CALL READY',
                      badgeColor: const Color(0xFF229ED9),
                      icon: Icons.public_rounded,
                      iconColor: const Color(0xFF229ED9),
                      gradient: const LinearGradient(
                        colors: <Color>[Color(0xFF0F253E), Color(0xFF0E1428)],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Mode 3: Unknown (Coming Soon)
                    _buildModeCard(
                      context,
                      mode: AppGameMode.unknown,
                      title: '3. Unknown Player',
                      subtitle: 'Anonymous Matchmaking',
                      description: 'Match anonymously with a mystery player online under the masquerade pact with Telegram video call verification.',
                      badge: 'COMING SOON',
                      badgeColor: AppColors.textDim,
                      icon: Icons.masks_rounded,
                      iconColor: Colors.white54,
                      gradient: const LinearGradient(
                        colors: <Color>[Color(0xFF1C1828), Color(0xFF120E1C)],
                      ),
                      isComingSoon: true,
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

  Widget _buildModeCard(
    BuildContext context, {
    required AppGameMode mode,
    required String title,
    required String subtitle,
    required String description,
    required String badge,
    required Color badgeColor,
    required IconData icon,
    required Color iconColor,
    required LinearGradient gradient,
    bool isComingSoon = false,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () => _selectMode(context, mode),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isComingSoon
                ? Colors.white12
                : (mode == AppGameMode.together ? AppColors.gold.withValues(alpha: 0.5) : const Color(0xFF229ED9).withValues(alpha: 0.5)),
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
                  isComingSoon ? 'Learn More' : 'Play This Mode',
                  style: TextStyle(
                    color: isComingSoon ? AppColors.textMuted : AppColors.gold,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.arrow_forward_rounded,
                  color: isComingSoon ? AppColors.textMuted : AppColors.gold,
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

