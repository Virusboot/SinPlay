import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/ads_service.dart';
import '../state/game_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'online_entry_screen.dart';
import 'setup_screen.dart';

class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key, required this.session});

  final GameSession session;

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AdsService.instance.maybeShowInterstitial();
    });
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.session;
    final players = List<Player>.from(game.players)
      ..sort((a, b) => b.points.compareTo(a.points));
    final totalPoints = players.fold<int>(0, (sum, p) => sum + p.points);
    final totalTokens = players.fold<int>(0, (sum, p) => sum + p.soulTokens);

    return Scaffold(
      backgroundColor: AppColors.night,
      body: NightBackground(
        child: SafeArea(
          child: Column(
            children: <Widget>[
              // Top Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: <Widget>[
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                      onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                    ),
                    Expanded(
                      child: Text(
                        'Game Summary',
                        textAlign: TextAlign.center,
                        style: AppTheme.heading(17, color: AppColors.goldSoft),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        // Golden Crown & Laurel Emblem
                        Container(
                          width: 86,
                          height: 86,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const RadialGradient(
                              colors: <Color>[
                                Color(0xFF6B451A),
                                Color(0xFF2E1A0A),
                              ],
                            ),
                            border: Border.all(color: AppColors.gold, width: 1.6),
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: AppColors.gold.withValues(alpha: 0.35),
                                blurRadius: 28,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Text('👑', style: TextStyle(fontSize: 44)),
                          ),
                        ),
                        const SizedBox(height: 14),

                        Text(
                          'Game Completed!',
                          style: AppTheme.heading(24, color: Colors.white).copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'A night of passionate bonding & deep intimacy',
                          style: AppTheme.body(13, color: AppColors.textMuted),
                        ),
                        const SizedBox(height: 24),

                        // Duo Partner Connection Badges
                        if (players.length >= 2) ...<Widget>[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            decoration: BoxDecoration(
                              color: AppColors.panel.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.gold.withValues(alpha: 0.25)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Row(
                                  children: <Widget>[
                                    Text(players[0].avatar, style: const TextStyle(fontSize: 24)),
                                    const SizedBox(width: 8),
                                    Text(
                                      players[0].name,
                                      style: AppTheme.body(14, color: Colors.white, weight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 14),
                                  child: Text('❤️', style: TextStyle(fontSize: 18)),
                                ),
                                Row(
                                  children: <Widget>[
                                    Text(players[1].avatar, style: const TextStyle(fontSize: 24)),
                                    const SizedBox(width: 8),
                                    Text(
                                      players[1].name,
                                      style: AppTheme.body(14, color: Colors.white, weight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],

                        // Stats Trio Cards (Points, Soul Tokens, Turns)
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: _buildStatTile(
                                icon: '⭐',
                                value: '+$totalPoints',
                                label: 'Points',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildStatTile(
                                icon: '💎',
                                value: '+$totalTokens',
                                label: 'Soul Tokens',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildStatTile(
                                icon: '🎲',
                                value: '${game.turnsDone}',
                                label: 'Turns',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),

                        // Actions
                        SizedBox(
                          width: double.infinity,
                          child: GlowButton(
                            label: 'Play Again',
                            icon: Icons.refresh_rounded,
                            onTap: () {
                              final nav = Navigator.of(context);
                              nav.pushReplacement(
                                MaterialPageRoute<void>(
                                  builder: (_) => game.isOnline
                                      ? const OnlineEntryScreen()
                                      : const SetupScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: GlowButton(
                            label: 'View Moments',
                            secondary: true,
                            icon: Icons.auto_awesome_rounded,
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Moments saved to session history!')),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                          icon: const Icon(Icons.home_rounded, color: AppColors.goldSoft, size: 18),
                          label: Text(
                            'Home',
                            style: AppTheme.body(13, color: AppColors.goldSoft, weight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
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

  Widget _buildStatTile({
    required String icon,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.panel.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.28),
          width: 1,
        ),
      ),
      child: Column(
        children: <Widget>[
          Text(icon, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTheme.heading(16, color: AppColors.goldSoft).copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTheme.body(11, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
