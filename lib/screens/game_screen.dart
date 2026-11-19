import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/game_controller.dart';
import '../state/settings_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'limits_screen.dart';
import 'summary_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.session});

  final GameSession session;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final Random _rng = Random();
  Timer? _shuffle;
  bool _rolling = false;
  Realm _fakeRealm = Realm.truth;
  int _fakeNumber = 1;
  bool _navigated = false;
  String? _shownReaction;
  Timer? _reactionTimer;

  @override
  void initState() {
    super.initState();
    widget.session.reaction.addListener(_onReaction);
  }

  @override
  void dispose() {
    widget.session.reaction.removeListener(_onReaction);
    _shuffle?.cancel();
    _reactionTimer?.cancel();
    super.dispose();
  }

  void _onReaction() {
    final emoji = widget.session.reaction.value;
    if (emoji == null || !mounted) return;
    setState(() => _shownReaction = emoji);
    _reactionTimer?.cancel();
    _reactionTimer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _shownReaction = null);
    });
  }

  void _roll() {
    final game = widget.session;
    final settings = context.read<SettingsController>();
    if (_rolling || !game.canAct || game.phase != GamePhase.idle) return;
    settings.thud();
    setState(() => _rolling = true);
    var ticks = 0;
    _shuffle?.cancel();
    _shuffle = Timer.periodic(const Duration(milliseconds: 70), (t) {
      ticks++;
      setState(() {
        _fakeRealm = Realm.values[_rng.nextInt(Realm.values.length)];
        _fakeNumber = 1 + _rng.nextInt(6);
      });
      if (ticks % 3 == 0) settings.tap();
      if (ticks >= 12) {
        t.cancel();
        game.roll();
        settings.thud();
        if (mounted) setState(() => _rolling = false);
      }
    });
  }

  Future<bool> _confirmLeave() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.panelElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Leave Session?', style: AppTheme.heading(18, color: AppColors.goldSoft)),
        content: Text(
          widget.session.isOnline
              ? 'The room will be closed and your partner will be notified.'
              : 'Your session progress will be saved. You can resume anytime from Home.',
          style: AppTheme.body(13, color: AppColors.textMuted),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Stay', style: TextStyle(color: Colors.white70)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Leave', style: TextStyle(color: AppColors.crimsonBright)),
          ),
        ],
      ),
    );
    return leave ?? false;
  }

  void _finish() => widget.session.finish();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.session,
      builder: (context, _) => _content(context, widget.session),
    );
  }

  Widget _content(BuildContext context, GameSession game) {
    if (game.closedMessage != null && !_navigated) {
      _navigated = true;
      final msg = game.closedMessage!;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        final nav = Navigator.of(context);
        final messenger = ScaffoldMessenger.of(context);
        await game.leave();
        nav.popUntil((r) => r.isFirst);
        messenger.showSnackBar(SnackBar(content: Text(msg)));
      });
    }

    if (!game.hasGame) {
      return const NightScaffold(body: SizedBox.shrink());
    }

    if (game.phase == GamePhase.finished && !_navigated) {
      _navigated = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => SummaryScreen(session: game),
          ),
        );
      });
    }

    if (game.levelUpMessage != null) {
      final msg = game.levelUpMessage!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        game.clearLevelUp();
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(msg)));
      });
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        if (game.phase == GamePhase.paused) {
          if (game.canResume) game.resume();
          return;
        }
        if (await _confirmLeave()) {
          await game.leave();
          nav.popUntil((r) => r.isFirst);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.night,
        body: NightBackground(
          child: SafeArea(
            child: Stack(
              children: <Widget>[
                Column(
                  children: <Widget>[
                    _buildScreenHeader(game),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 320),
                        child: game.phase == GamePhase.cardShown
                            ? _CardView(
                                key: const ValueKey('card'),
                                game: game,
                                onBack: () async {
                                  if (await _confirmLeave()) {
                                    await game.leave();
                                    if (context.mounted) {
                                      Navigator.of(context).popUntil((r) => r.isFirst);
                                    }
                                  }
                                },
                              )
                            : _DiceView(
                                key: const ValueKey('dice'),
                                game: game,
                                rolling: _rolling,
                                fakeRealm: _fakeRealm,
                                fakeNumber: _fakeNumber,
                                onRoll: _roll,
                                onPause: game.pause,
                              ),
                      ),
                    ),
                  ],
                ),

                // Floating Reaction Burst
                if (_shownReaction != null)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Center(
                        child: TweenAnimationBuilder<double>(
                          key: ValueKey<String>('r-$_shownReaction'),
                          tween: Tween<double>(begin: 0.3, end: 1.15),
                          duration: const Duration(milliseconds: 450),
                          curve: Curves.easeOutBack,
                          builder: (context, v, child) =>
                              Transform.scale(scale: v, child: child),
                          child: Text(
                            _shownReaction!,
                            style: const TextStyle(fontSize: 110),
                          ),
                        ),
                      ),
                    ),
                  ),

                // Pause / Safe Word Overlay
                if (game.phase == GamePhase.paused)
                  _PauseOverlay(
                    canResume: game.canResume,
                    pausedBy: game.pausedByName,
                    onResume: game.resume,
                    onLimits: (game.supportsLimits && game is GameController)
                        ? () async {
                            final settings = context.read<SettingsController>();
                            await Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const LimitsScreen(),
                              ),
                            );
                            game.updateLimits(
                              blockedTags: settings.blockedTags,
                              maxLevel: settings.maxLevel,
                            );
                          }
                        : null,
                    onFinish: _finish,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Screen 7 & 8 Dynamic Header
  Widget _buildScreenHeader(GameSession game) {
    final realm = game.diceRealm ?? Realm.truth;
    final isCard = game.phase == GamePhase.cardShown;

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          if (isCard)
            IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () async {
                if (await _confirmLeave()) {
                  await game.leave();
                  if (mounted) {
                    Navigator.of(context).popUntil((r) => r.isFirst);
                  }
                }
              },
            )
          else
            Row(
              children: <Widget>[
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF22C55E), // Live Emerald Dot
                    boxShadow: <BoxShadow>[
                      BoxShadow(color: Color(0xFF22C55E), blurRadius: 6, spreadRadius: 1),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Game in Progress',
                  style: AppTheme.heading(13, color: Colors.white).copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

          if (isCard)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(realm.emoji, style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 6),
                Text(
                  '${realm.label} Realm',
                  style: AppTheme.heading(14, color: AppColors.goldSoft).copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),

          // Turn Counter (e.g. "Turn 3 / 20")
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Text(
              'Turn ${game.turnsDone + 1} / 20',
              style: AppTheme.body(11, color: AppColors.goldSoft).copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Screen 7: Dice View ─────────────────────────

class _DiceView extends StatelessWidget {
  const _DiceView({
    super.key,
    required this.game,
    required this.rolling,
    required this.fakeRealm,
    required this.fakeNumber,
    required this.onRoll,
    required this.onPause,
  });

  final GameSession game;
  final bool rolling;
  final Realm fakeRealm;
  final int fakeNumber;
  final VoidCallback onRoll;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) {
    final realm = rolling ? fakeRealm : (game.diceRealm ?? Realm.truth);
    final isMyTurn = game.canAct;
    final playerName = isMyTurn ? 'Your Turn' : "${game.current.name}'s Turn";

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        children: <Widget>[
          const Spacer(flex: 1),

          // Title & Player
          Text(
            playerName,
            style: AppTheme.body(14, color: AppColors.goldSoft, weight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            isMyTurn ? 'Roll the Dice' : 'Waiting for Partner',
            style: AppTheme.heading(26, color: Colors.white).copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),

          const Spacer(flex: 2),

          // Celestial Pedestal Stage with 3D Gold Die
          GestureDetector(
            onTap: rolling || !isMyTurn ? null : onRoll,
            child: _buildCelestialPedestal(realm),
          ),

          const Spacer(flex: 2),

          // Next Realm Badge & Intensity Indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.panelElevated,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(realm.emoji, style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 8),
                Text(
                  realm.label,
                  style: AppTheme.heading(13, color: Colors.white).copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Intensity: ${game.unlockedLevel.label} 💜 (Level ${game.unlockedLevel.index + 1} of 4)',
            style: AppTheme.body(12, color: AppColors.textMuted),
          ),

          const Spacer(flex: 3),

          // Bottom Action Bar (Screen 7: ✦ , Large Gold "🎲 Roll" Pill, •••)
          Row(
            children: <Widget>[
              // Left: Safe Word / Sparkle Button
              IconButton.filled(
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.panelElevated,
                  foregroundColor: AppColors.goldSoft,
                  padding: const EdgeInsets.all(14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                  ),
                ),
                icon: const Icon(Icons.auto_awesome, size: 20),
                onPressed: () {
                  context.read<SettingsController>().tap();
                  onPause();
                },
              ),
              const SizedBox(width: 12),

              // Center: Large Champagne Gold Pill "🎲 Roll"
              Expanded(
                child: SizedBox(
                  height: 56,
                  child: GlowButton(
                    label: rolling ? 'Rolling...' : 'Roll',
                    icon: Icons.casino_rounded,
                    onTap: rolling || !isMyTurn ? null : onRoll,
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Right: Options Button
              IconButton.filled(
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.panelElevated,
                  foregroundColor: AppColors.textMuted,
                  padding: const EdgeInsets.all(14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                  ),
                ),
                icon: const Icon(Icons.more_horiz_rounded, size: 20),
                onPressed: () {
                  context.read<SettingsController>().tap();
                  onPause();
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  /// Screen 7 Celestial Glowing Pedestal with 3D Gold & Obsidian Die
  Widget _buildCelestialPedestal(Realm realm) {
    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        // Outer Radial Glowing Ring
        Container(
          width: 220,
          height: 220,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: <Color>[
                AppColors.gold.withValues(alpha: 0.15),
                AppColors.violetGlow.withValues(alpha: 0.08),
                Colors.transparent,
              ],
            ),
          ),
        ),

        // Pedestal Ring
        Container(
          width: 170,
          height: 170,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF160A22),
            border: Border.all(
              color: AppColors.gold.withValues(alpha: 0.35),
              width: 1.5,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: AppColors.gold.withValues(alpha: 0.2),
                blurRadius: 28,
                spreadRadius: 2,
              ),
            ],
          ),
        ),

        // 3D Gold & Obsidian Isometric Die
        AnimatedScale(
          scale: rolling ? 1.08 : 1.0,
          duration: const Duration(milliseconds: 90),
          child: AnimatedRotation(
            turns: rolling ? 0.08 : 0.0,
            duration: const Duration(milliseconds: 90),
            child: _Die3D(number: rolling ? fakeNumber : game.diceValue, realm: realm),
          ),
        ),
      ],
    );
  }
}

class _Die3D extends StatelessWidget {
  const _Die3D({required this.number, required this.realm});

  final int number;
  final Realm realm;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 108,
      height: 108,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const RadialGradient(
          center: Alignment(-0.35, -0.35),
          radius: 1.2,
          colors: <Color>[
            Color(0xFF321E0F),
            Color(0xFF1A0F05),
            Color(0xFF0D0602),
          ],
        ),
        border: Border.all(color: AppColors.goldSoft, width: 2.2),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.gold.withValues(alpha: 0.45),
            blurRadius: 24,
            spreadRadius: 2,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.8),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(realm.emoji, style: const TextStyle(fontSize: 34)),
            const SizedBox(height: 2),
            Text(
              '$number',
              style: AppTheme.heading(24, color: AppColors.goldSoft).copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── Screen 8: Card View ─────────────────────────

class _CardView extends StatelessWidget {
  const _CardView({super.key, required this.game, required this.onBack});

  final GameSession game;
  final VoidCallback onBack;

  static const List<String> _quickReactions = <String>[
    '❤️', '🔥', '🥰', '😂', '🥵'
  ];

  @override
  Widget build(BuildContext context) {
    final card = game.card;
    final realm = game.diceRealm ?? Realm.truth;
    final level = game.cardLevel ?? Level.sweet;
    final settings = context.read<SettingsController>();

    return Column(
      children: <Widget>[
        // Main Stage with Card and Floating Reactions Column
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 8, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                // Royal Filigree Tarot Card
                Expanded(
                  child: card == null
                      ? GlassPanel(
                          child: Center(
                            child: Text(
                              'No cards left in this realm. Roll again!',
                              style: AppTheme.body(14),
                            ),
                          ),
                        )
                      : TweenAnimationBuilder<double>(
                          key: ValueKey<String>(card.id),
                          tween: Tween<double>(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.easeOutBack,
                          builder: (context, v, child) {
                            final angle = (1 - v.clamp(0.0, 1.0)) * (pi / 2);
                            return Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.identity()
                                ..setEntry(3, 2, 0.0012)
                                ..rotateY(angle),
                              child: Opacity(opacity: v.clamp(0.0, 1.0), child: child),
                            );
                          },
                          child: _RoyalTarotCard(
                            realm: realm,
                            level: level,
                            text: game.cardText,
                            seconds: card.seconds ?? 60,
                            playerName: game.current.name,
                          ),
                        ),
                ),

                const SizedBox(width: 10),

                // Screen 8 & 9 Right-side Floating Reaction Column
                _buildReactionColumn(settings),
              ],
            ),
          ),
        ),

        // Screen 8 Bottom Action Buttons: [ ⏮ Skip ]  [ Done ✔ (Gold) ]  [ ♥ +10 ]
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Row(
            children: <Widget>[
              // Skip Pill Button
              InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () {
                  settings.tap();
                  game.decline();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.panelElevated,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(Icons.skip_previous_rounded, color: Colors.white70, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        'Skip',
                        style: AppTheme.body(13, color: Colors.white, weight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Done ✔ (Large Champagne Gold Pill)
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: GlowButton(
                    label: 'Done ✔',
                    onTap: card == null
                        ? null
                        : () {
                            settings.thud();
                            game.accept();
                          },
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // +10 Points Pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.panelElevated,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(Icons.favorite_rounded, color: AppColors.crimsonBright, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      '+${level.points}',
                      style: AppTheme.body(13, color: AppColors.goldSoft, weight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Screen 8 Right Floating Reaction Bar
  Widget _buildReactionColumn(SettingsController settings) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        for (final emoji in _quickReactions)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {
                settings.tap();
                game.sendReaction(emoji);
              },
              child: Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.panelElevated.withValues(alpha: 0.9),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.4),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Text(emoji, style: const TextStyle(fontSize: 20)),
              ),
            ),
          ),
      ],
    );
  }
}

/// Screen 8 Royal Filigree Tarot Card
class _RoyalTarotCard extends StatelessWidget {
  const _RoyalTarotCard({
    required this.realm,
    required this.level,
    required this.text,
    required this.seconds,
    required this.playerName,
  });

  final Realm realm;
  final Level level;
  final String text;
  final int seconds;
  final String playerName;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const RadialGradient(
          center: Alignment(0.0, -0.4),
          radius: 1.25,
          colors: <Color>[
            Color(0xFF2E133A),
            Color(0xFF14071E),
            Color(0xFF09040D),
          ],
        ),
        border: Border.all(color: AppColors.gold, width: 1.8),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.gold.withValues(alpha: 0.25),
            blurRadius: 26,
            spreadRadius: 1,
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.7),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: <Widget>[
            // Inner Royal Filigree Outline
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.goldSoft.withValues(alpha: 0.35),
                      width: 1.0,
                    ),
                  ),
                ),
              ),
            ),

            // Card Body Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
              child: Column(
                children: <Widget>[
                  // Top Emblem & Title
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.panelElevated,
                      border: Border.all(color: AppColors.gold, width: 1.2),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: AppColors.gold.withValues(alpha: 0.3),
                          blurRadius: 14,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(realm.emoji, style: const TextStyle(fontSize: 26)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    realm.label,
                    style: AppTheme.heading(18, color: Colors.white).copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: 1,
                    width: 60,
                    decoration: const BoxDecoration(
                      gradient: AppColors.sinPlayGold,
                    ),
                  ),

                  const Spacer(flex: 2),

                  // Hinglish Question Prompt
                  Text(
                    text,
                    textAlign: TextAlign.center,
                    style: AppTheme.heading(18, color: Colors.white).copyWith(
                      height: 1.55,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const Spacer(flex: 3),

                  // Timer Pill (Screen 8: ⏱ 01:00)
                  _CardTimer(seconds: seconds),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardTimer extends StatefulWidget {
  const _CardTimer({required this.seconds});
  final int seconds;

  @override
  State<_CardTimer> createState() => _CardTimerState();
}

class _CardTimerState extends State<_CardTimer> {
  Timer? _t;
  late int _left = widget.seconds;
  bool _running = false;

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  void _toggle() {
    if (_running) {
      _t?.cancel();
      setState(() => _running = false);
      return;
    }
    if (_left <= 0) _left = widget.seconds;
    setState(() => _running = true);
    _t = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _left -= 1);
      if (_left <= 0) {
        t.cancel();
        setState(() => _running = false);
        context.read<SettingsController>().thud();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final m = (_left ~/ 60).toString().padLeft(2, '0');
    final s = (_left % 60).toString().padLeft(2, '0');
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: _toggle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.panelElevated,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _running ? AppColors.gold : Colors.white.withValues(alpha: 0.12),
          ),
          boxShadow: _running
              ? <BoxShadow>[
                  BoxShadow(
                    color: AppColors.gold.withValues(alpha: 0.3),
                    blurRadius: 10,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              _running ? Icons.pause_rounded : Icons.timer_outlined,
              size: 16,
              color: AppColors.goldSoft,
            ),
            const SizedBox(width: 6),
            Text(
              '$m:$s',
              style: AppTheme.heading(14, color: AppColors.goldSoft).copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── Pause / safe word ─────────────────────────

class _PauseOverlay extends StatelessWidget {
  const _PauseOverlay({
    required this.canResume,
    required this.pausedBy,
    required this.onResume,
    required this.onLimits,
    required this.onFinish,
  });

  final bool canResume;
  final String? pausedBy;
  final VoidCallback onResume;
  final VoidCallback? onLimits;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: AppColors.night.withValues(alpha: 0.96),
        padding: const EdgeInsets.all(28),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.06),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: const Center(
                    child: Text('🕊️', style: TextStyle(fontSize: 48)),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Session Paused', style: AppTheme.heading(26, color: AppColors.goldSoft)),
                const SizedBox(height: 10),
                Text(
                  canResume
                      ? 'No rush at all. Talk to each other, take a sip of water, and continue whenever you are both ready.'
                      : '${pausedBy ?? 'Partner'} paused the session. Give them space. When they are ready, they will resume.',
                  textAlign: TextAlign.center,
                  style: AppTheme.body(14, color: AppColors.textMuted).copyWith(
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),
                if (canResume) ...<Widget>[
                  SizedBox(
                    width: double.infinity,
                    child: GlowButton(
                      label: 'Resume Session',
                      icon: Icons.play_arrow_rounded,
                      onTap: onResume,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (onLimits != null) ...<Widget>[
                  SizedBox(
                    width: double.infinity,
                    child: GlowButton(
                      label: 'Adjust Boundaries',
                      icon: Icons.shield_moon_outlined,
                      secondary: true,
                      onTap: onLimits,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                SizedBox(
                  width: double.infinity,
                  child: GlowButton(
                    label: 'End Session',
                    icon: Icons.nightlight_round,
                    secondary: true,
                    onTap: onFinish,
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
