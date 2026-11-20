import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/ads_service.dart';
import '../state/game_controller.dart';
import '../state/online_controller.dart';
import '../state/settings_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/telegram_call_banner.dart';
import 'custom_cards_screen.dart';
import 'game_category_screen.dart';
import 'game_mode_screen.dart';
import 'game_screen.dart';
import 'jenga_game_screen.dart';
import 'lobby_screen.dart';
import 'limits_screen.dart';
import 'roleplay_game_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameController>();
    final online = context.watch<OnlineGameController>();
    final settings = context.watch<SettingsController>();
    final canContinue = game.hasGame &&
        game.phase != GamePhase.finished &&
        game.turnsDone > 0;

    return Scaffold(
      backgroundColor: AppColors.night,
      body: NightBackground(
        child: SafeArea(
          child: Column(
            children: <Widget>[
              // Top Bar: SinPlay Logo on Left, Settings on Right
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 16, 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    const SinPlayLogo(height: 48),
                    Row(
                      children: <Widget>[
                        IconButton(
                          icon: Icon(
                            settings.haptics
                                ? Icons.vibration_rounded
                                : Icons.smartphone_rounded,
                            color: AppColors.textMuted,
                            size: 20,
                          ),
                          tooltip: 'Haptics Feedback',
                          onPressed: () => settings.setHaptics(!settings.haptics),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.settings_outlined,
                            color: AppColors.goldSoft,
                            size: 24,
                          ),
                          tooltip: 'Settings',
                          onPressed: () => _go(context, const SettingsScreen()),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: <Widget>[
                      // Hero Banner: The Ultimate Couples Game
                      _buildHeroBanner(),
                      const SizedBox(height: 20),

                      // If a game is active: Quick Resume Card
                      if (canContinue) ...<Widget>[
                        GlassPanel(
                          padding: const EdgeInsets.all(18),
                          borderColor: AppColors.gold.withValues(alpha: 0.6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Row(
                                    children: <Widget>[
                                      Text(game.current.avatar, style: const TextStyle(fontSize: 22)),
                                      const SizedBox(width: 8),
                                      Text(
                                        "${game.current.name}'s Turn",
                                        style: AppTheme.heading(15, color: Colors.white),
                                      ),
                                    ],
                                  ),
                                  PactBadge(
                                    '${game.unlockedLevel.emoji} ${game.unlockedLevel.label.toUpperCase()}',
                                    color: AppColors.gold,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Turn #${game.turnsDone + 1} • In progress',
                                style: AppTheme.body(12, color: AppColors.textMuted),
                              ),
                              const SizedBox(height: 14),
                              SizedBox(
                                width: double.infinity,
                                child: GlowButton(
                                  label: 'Resume Intimate Session',
                                  icon: Icons.play_arrow_rounded,
                                  onTap: () => _go(context, GameScreen(session: game)),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                      ],

                      // 2 Main Mode Cards (Together & Long Distance)
                      Row(
                        children: <Widget>[
                          // Together (One Phone, Together)
                          Expanded(
                            child: _buildModeCard(
                              title: 'Together',
                              subtitle: 'One Phone,\nTogether',
                              icon: Icons.favorite_rounded,
                              isPrimary: true,
                              badge: 'POPULAR',
                              onTap: () => _go(context, const GameCategoryScreen(gameMode: AppGameMode.together)),
                            ),
                          ),
                          const SizedBox(width: 14),
                          // Long Distance (Two Phones, Stay Connected)
                          Expanded(
                            child: _buildModeCard(
                              title: 'Long Distance',
                              subtitle: online.active
                                  ? 'Room ${online.code}\nTap to Rejoin'
                                  : 'Two Phones,\nVideo Call Sync',
                              icon: Icons.public_rounded,
                              isPrimary: false,
                              badge: online.active ? 'LIVE' : null,
                              onTap: () {
                                if (online.active) {
                                  _go(
                                    context,
                                    online.hasGame
                                        ? GameScreen(session: online)
                                        : const LobbyScreen(),
                                  );
                                } else {
                                  _go(context, const GameCategoryScreen(gameMode: AppGameMode.longDistance));
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Jenga (1 to 100) & Roleplay Direct Launchers
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _buildSmallCategoryCard(
                              title: 'Jenga 1 to 100',
                              subtitle: '100 Intimacy Poses',
                              icon: Icons.view_in_ar_rounded,
                              color: AppColors.crimson,
                              onTap: () => _go(context, const JengaGameScreen()),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildSmallCategoryCard(
                              title: 'Roleplay Stories',
                              subtitle: 'Erotic Story Acts',
                              icon: Icons.theater_comedy_rounded,
                              color: AppColors.violetGlow,
                              onTap: () => _go(context, const RoleplayGameScreen()),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Telegram Video Call Connect Bar (Step 6)
                      const TelegramCallBanner(),
                      const SizedBox(height: 20),

                      // Quick Action Row (4 Icons)
                      _buildQuickActionRow(context),
                      const SizedBox(height: 20),

                      // Unlock Premium Packs Banner
                      _buildPremiumBanner(context),
                    ],
                  ),
                ),
              ),

              const BannerAdBox(),
            ],
          ),
        ),
      ),
    );
  }

  /// Hero Couple Banner
  Widget _buildHeroBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const RadialGradient(
          center: Alignment(0.6, -0.4),
          radius: 1.2,
          colors: <Color>[
            Color(0xFF38124E),
            Color(0xFF1E0A2B),
            Color(0xFF12061A),
          ],
        ),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.35),
          width: 1.2,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.violet.withValues(alpha: 0.15),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'The Ultimate',
            style: AppTheme.heading(18, color: AppColors.goldSoft).copyWith(
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Couples Game',
            style: AppTheme.heading(26, color: Colors.white).copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              for (final tag in <String>['Play', 'Dare', 'Explore', 'Bond']) ...<Widget>[
                Text(
                  tag,
                  style: AppTheme.body(11, color: AppColors.textMuted).copyWith(
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                  ),
                ),
                if (tag != 'Bond')
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text('•', style: TextStyle(color: AppColors.gold.withValues(alpha: 0.5))),
                  ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  /// Mode Card (Saath Baithe or Long Distance)
  Widget _buildModeCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isPrimary,
    String? badge,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: isPrimary
            ? AppColors.sinPlayPurple
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  AppColors.panelElevated.withValues(alpha: 0.85),
                  AppColors.panel.withValues(alpha: 0.95),
                ],
              ),
        border: Border.all(
          color: isPrimary
              ? AppColors.gold.withValues(alpha: 0.6)
              : AppColors.gold.withValues(alpha: 0.25),
          width: 1.2,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Top Icon + Arrow
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isPrimary
                            ? AppColors.gold.withValues(alpha: 0.2)
                            : Colors.white.withValues(alpha: 0.06),
                        border: Border.all(
                          color: isPrimary
                              ? AppColors.goldSoft
                              : Colors.white12,
                          width: 1,
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          icon,
                          color: isPrimary ? AppColors.goldSoft : Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.gold.withValues(alpha: 0.18),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          color: AppColors.goldSoft,
                          size: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // Title
                Text(
                  title,
                  style: AppTheme.heading(16, color: Colors.white).copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),

                // Subtitle
                Text(
                  subtitle,
                  style: AppTheme.body(12, color: AppColors.textMuted).copyWith(
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSmallCategoryCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.panelElevated,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1.2),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: AppTheme.heading(13, color: Colors.white, weight: FontWeight.w700),
                      ),
                      Text(
                        subtitle,
                        style: AppTheme.body(10, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios_rounded, color: color.withValues(alpha: 0.6), size: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 4-Icon Action Row (How to Play, Card Packs, Custom Cards, Safety)
  Widget _buildQuickActionRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: <Widget>[
        _buildActionIcon(
          icon: Icons.menu_book_rounded,
          label: 'How to Play',
          onTap: () => _showHowToPlay(context),
        ),
        _buildActionIcon(
          icon: Icons.style_rounded,
          label: 'Card Packs',
          onTap: () => _showPacksInfo(context),
        ),
        _buildActionIcon(
          icon: Icons.edit_note_rounded,
          label: 'Custom Cards',
          onTap: () => _go(context, const CustomCardsScreen()),
        ),
        _buildActionIcon(
          icon: Icons.shield_moon_outlined,
          label: 'Safety',
          onTap: () => _go(context, const LimitsScreen()),
        ),
      ],
    );
  }

  Widget _buildActionIcon({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: Column(
          children: <Widget>[
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                color: AppColors.panelElevated,
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.25),
                  width: 1,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Center(
                child: Icon(icon, color: AppColors.goldSoft, size: 22),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: AppTheme.body(11, color: AppColors.textMuted).copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Premium Banner
  Widget _buildPremiumBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: <Color>[
            Color(0xFF2E103B),
            Color(0xFF1B0724),
          ],
        ),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.4),
          width: 1,
        ),
      ),
      child: Row(
        children: <Widget>[
          const Text('👑', style: TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Unlock Premium Packs',
                  style: AppTheme.heading(13, color: AppColors.goldSoft).copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '100+ Exclusive Cards & Themes',
                  style: AppTheme.body(11, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.goldSoft, size: 14),
        ],
      ),
    );
  }

  void _showHowToPlay(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('How to Play SinPlay', style: AppTheme.heading(18)),
        content: Text(
          '1. Choose your Mode: "Saath Baithe" for passing one phone, or "Long Distance" to sync two phones.\n\n'
          '2. Take turns rolling the dice to draw Truths, Dares, and Temptation prompts.\n\n'
          '3. Complete cards to earn points. Skip anytime freely with zero penalties.',
          style: AppTheme.body(13, color: AppColors.textMuted).copyWith(height: 1.5),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Got it', style: TextStyle(color: AppColors.gold)),
          ),
        ],
      ),
    );
  }

  void _showPacksInfo(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Intimacy Packs', style: AppTheme.heading(18)),
        content: Text(
          '• Sweet (Level 1): Warm compliments & emotional bonding.\n'
          '• Flirty (Level 2): Playful banter, neck kisses & teasing.\n'
          '• Spicy (Level 3): Seductive desires & physical touch.\n'
          '• Forbidden (Level 4): 18+ Uncensored fantasies & raw chemistry.',
          style: AppTheme.body(13, color: AppColors.textMuted).copyWith(height: 1.5),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close', style: TextStyle(color: AppColors.gold)),
          ),
        ],
      ),
    );
  }

  void _go(BuildContext context, Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }
}
