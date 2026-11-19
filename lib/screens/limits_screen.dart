import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/game_controller.dart';
import '../state/settings_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'game_screen.dart';

class LimitsScreen extends StatefulWidget {
  const LimitsScreen({super.key, this.isSetupFlow = false});

  final bool isSetupFlow;

  @override
  State<LimitsScreen> createState() => _LimitsScreenState();
}

class _LimitsScreenState extends State<LimitsScreen> {
  bool _mutualConsent = true;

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
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: <Widget>[
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    Expanded(
                      child: Text(
                        'Consent & Limits',
                        textAlign: TextAlign.center,
                        style: AppTheme.heading(17, color: AppColors.goldSoft),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  physics: const BouncingScrollPhysics(),
                  children: <Widget>[
                    // Hero Shield
                    Center(
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.panelElevated,
                          border: Border.all(color: AppColors.gold, width: 1.4),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: AppColors.gold.withValues(alpha: 0.25),
                              blurRadius: 20,
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Icon(Icons.shield_outlined, color: AppColors.gold, size: 36),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    Text(
                      'Play Safe, Play Freely',
                      textAlign: TextAlign.center,
                      style: AppTheme.heading(22, color: Colors.white).copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Set your boundaries. Disliked categories will never appear in the game.',
                      textAlign: TextAlign.center,
                      style: AppTheme.body(13, color: AppColors.textMuted).copyWith(height: 1.4),
                    ),
                    const SizedBox(height: 24),

                    // Section: Your Hard Limits (Never Show)
                    const SectionLabel('Your Hard Limits (Never Show)'),
                    const SizedBox(height: 4),

                    // 2-Column Grid
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: <Widget>[
                        for (final tag in CardTags.all)
                          _buildLimitChip(
                            label: CardTags.label(tag),
                            isBlocked: settings.blockedTags.contains(tag),
                            onTap: () {
                              settings.tap();
                              settings.toggleTag(tag);
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Mutual Consent Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.panel.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.gold.withValues(alpha: 0.35)),
                      ),
                      child: Row(
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.gold.withValues(alpha: 0.15),
                            ),
                            child: const Text('🤝', style: TextStyle(fontSize: 22)),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'Mutual Consent',
                                  style: AppTheme.heading(14, color: Colors.white),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'I agree to play only with respect, comfort and full consent.',
                                  style: AppTheme.body(12, color: AppColors.textMuted),
                                ),
                              ],
                            ),
                          ),
                          Checkbox(
                            value: _mutualConsent,
                            activeColor: AppColors.gold,
                            checkColor: AppColors.goldText,
                            onChanged: (v) => setState(() => _mutualConsent = v ?? false),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Bottom CTA
                    SizedBox(
                      width: double.infinity,
                      child: GlowButton(
                        label: widget.isSetupFlow ? 'Create Game' : 'Save Boundaries',
                        icon: widget.isSetupFlow ? Icons.casino_rounded : Icons.check_circle_outline_rounded,
                        onTap: () {
                          if (!_mutualConsent) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please confirm mutual consent to play.')),
                            );
                            return;
                          }
                          settings.thud();
                          if (widget.isSetupFlow) {
                            final game = context.read<GameController>();
                            final s = settings.storage;
                            game.start(
                              newPlayers: <Player>[
                                Player(name: s.name1, avatarIndex: s.avatar1),
                                Player(name: s.name2, avatarIndex: s.avatar2),
                              ],
                              blockedTags: settings.blockedTags,
                              maxLevel: settings.maxLevel,
                              customCards: settings.customCards,
                            );
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute<void>(builder: (_) => GameScreen(session: game)),
                            );
                          } else {
                            Navigator.of(context).maybePop();
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLimitChip({
    required String label,
    required bool isBlocked,
    required VoidCallback onTap,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            width: (MediaQuery.of(context).size.width - 50) / 2,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: isBlocked
                  ? AppColors.crimson.withValues(alpha: 0.2)
                  : AppColors.panelElevated,
              border: Border.all(
                color: isBlocked
                    ? AppColors.crimsonBright
                    : Colors.white.withValues(alpha: 0.12),
                width: 1,
              ),
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  isBlocked ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                  size: 18,
                  color: isBlocked ? AppColors.crimsonBright : AppColors.textMuted,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(
                      13,
                      color: isBlocked ? Colors.white : AppColors.textMuted,
                      weight: isBlocked ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
