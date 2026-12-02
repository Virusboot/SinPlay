import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../data/couple_deck_data.dart';
import '../state/settings_controller.dart';
import '../widgets/luxury_motion.dart';
import 'game_summary_screen.dart';

enum TruthDareView {
  challenge,
  roll,
}

/// Screen: Truth & Dare Game Screen (Figma Exact Match)
/// Supports both:
/// 1. Challenge Card Phase (Exact match to Figma Dare card with countdown timer & Challenge Complete CTA)
/// 2. Roll Phase (Exact match to 3D dice sticker & Roll Again CTA)
class TruthDareScreen extends StatefulWidget {
  const TruthDareScreen({
    super.key,
    this.initialView = TruthDareView.roll,
  });

  final TruthDareView initialView;

  @override
  State<TruthDareScreen> createState() => _TruthDareScreenState();
}

class _TruthDareScreenState extends State<TruthDareScreen>
    with SingleTickerProviderStateMixin {
  final Random _rng = Random();
  late AnimationController _diceAnimController;

  late TruthDareView _currentView;
  bool _hasRolledResult = false;
  String _rolledCategory = 'DARE';
  String _selectedThemeFilter = 'All';

  static const List<String> _themeFilters = <String>[
    'All',
    'Romantic',
    'Dark',
    'Wild',
    'Dirty',
    'Friendship',
  ];

  int _round = 1;
  final int _maxRounds = 10;
  int _rolledValue = 5;
  int _activePlayerIndex = 0;
  int _p1Score = 0;
  int _p2Score = 0;

  String get _p1Name => context.read<SettingsController>().player1Name;
  String get _p2Name => context.read<SettingsController>().player2Name;
  String get _activePlayer => _activePlayerIndex == 0 ? _p1Name : _p2Name;

  // Challenge specifics
  String _category = 'DARE';
  String _theme = 'Romantic Dares';
  String _emoji = '❤️';
  int _points = 20;
  String _prompt = '30 seconds tak meri eyes mein dekho bina smile ya blink kiye.';
  String? _challengeImage;
  String _subnote = 'Feel the unspoken tension.';

  // Timer specifics
  int _secondsLeft = 30;
  bool _isTimerRunning = true;
  Timer? _countdownTimer;

  bool _isRolling = false;

  final DateTime _sessionStartTime = DateTime.now();
  final List<Map<String, dynamic>> _challenges = <Map<String, dynamic>>[];

  @override
  void initState() {
    super.initState();
    _currentView = widget.initialView;
    // Ingest all 200 tailored 2-player couple challenges
    for (final card in kCoupleDeck) {
      _challenges.add(<String, dynamic>{
        'category': card.category,
        'theme': card.theme,
        'emoji': card.emoji,
        'points': card.points,
        'prompt': card.prompt,
        'image': card.image,
        'subnote': card.subnote,
        'time': card.seconds,
      });
    }

    // Pick initial challenge from couple deck (prefer DARE to match Figma reference)
    if (_challenges.isNotEmpty) {
      final initial = _challenges.firstWhere(
        (c) => c['category'] == 'DARE',
        orElse: () => _challenges.first,
      );
      _category = initial['category'] as String;
      _theme = initial['theme'] as String;
      _emoji = initial['emoji'] as String;
      _points = initial['points'] as int;
      _prompt = initial['prompt'] as String;
      _challengeImage = initial['image'] as String?;
      _subnote = initial['subnote'] as String;
      _secondsLeft = initial['time'] as int;
    }

    _diceAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    if (_currentView == TruthDareView.challenge) {
      _startTimer();
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _diceAnimController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isTimerRunning) return;
      if (_secondsLeft > 0) {
        setState(() => _secondsLeft--);
      } else {
        timer.cancel();
      }
    });
  }

  void _toggleTimer() {
    final settings = context.read<SettingsController>();
    settings.tap();
    setState(() => _isTimerRunning = !_isTimerRunning);
  }

  void _onChallengeComplete() {
    final settings = context.read<SettingsController>();
    settings.thud();

    if (_round >= _maxRounds && _activePlayerIndex == 1) {
      _countdownTimer?.cancel();
      final elapsed = max(1, DateTime.now().difference(_sessionStartTime).inMinutes);
      final finalP2 = _p2Score + _points;
      Navigator.pushReplacement(
        context,
        luxuryRoute(
          GameSummaryScreen(
            turns: _round,
            totalPoints: _p1Score + finalP2,
            timePlayedMinutes: elapsed,
            player1Name: _p1Score >= finalP2 ? _p1Name : _p2Name,
            player1Points: max(_p1Score, finalP2),
            player2Name: _p1Score >= finalP2 ? _p2Name : _p1Name,
            player2Points: min(_p1Score, finalP2),
          ),
        ),
      );
      return;
    }

    setState(() {
      if (_activePlayerIndex == 0) {
        _p1Score += _points;
        _activePlayerIndex = 1;
      } else {
        _p2Score += _points;
        _activePlayerIndex = 0;
        if (_round < _maxRounds) _round++;
      }

      // Return to roll screen for the next player's turn
      _countdownTimer?.cancel();
      _hasRolledResult = false;
      _currentView = TruthDareView.roll;
    });
  }

  void _onSkip() {
    final settings = context.read<SettingsController>();
    settings.tap();

    if (_round >= _maxRounds && _activePlayerIndex == 1) {
      _countdownTimer?.cancel();
      final elapsed = max(1, DateTime.now().difference(_sessionStartTime).inMinutes);
      Navigator.pushReplacement(
        context,
        luxuryRoute(
          GameSummaryScreen(
            turns: _round,
            totalPoints: _p1Score + _p2Score,
            timePlayedMinutes: elapsed,
            player1Name: _p1Score >= _p2Score ? _p1Name : _p2Name,
            player1Points: max(_p1Score, _p2Score),
            player2Name: _p1Score >= _p2Score ? _p2Name : _p1Name,
            player2Points: min(_p1Score, _p2Score),
          ),
        ),
      );
      return;
    }

    setState(() {
      if (_activePlayerIndex == 0) {
        _activePlayerIndex = 1;
      } else {
        _activePlayerIndex = 0;
        if (_round < _maxRounds) _round++;
      }

      _countdownTimer?.cancel();
      _hasRolledResult = false;
      _currentView = TruthDareView.roll;
    });
  }

  void _onRollDice() {
    if (_isRolling) return;

    final settings = context.read<SettingsController>();
    settings.thud();

    setState(() => _isRolling = true);
    _diceAnimController.forward(from: 0.0).then((_) {
      if (!mounted) return;
      final rolled = _rng.nextInt(6) + 1;
      final isTruth = _rng.nextBool();
      final targetCategory = isTruth ? 'TRUTH' : 'DARE';

      final byCategory = _challenges
          .where((c) => (c['category'] as String).toUpperCase() == targetCategory)
          .toList();
      final byTheme = _selectedThemeFilter == 'All'
          ? byCategory
          : byCategory
              .where((c) => (c['theme'] as String)
                  .toLowerCase()
                  .contains(_selectedThemeFilter.toLowerCase()))
              .toList();
      final pool = byTheme.isNotEmpty
          ? byTheme
          : (byCategory.isNotEmpty ? byCategory : _challenges);
      final ch = pool[_rng.nextInt(pool.length)];

      setState(() {
        _isRolling = false;
        _rolledValue = rolled;
        _rolledCategory = targetCategory;
        _hasRolledResult = true;

        _category = ch['category'] as String;
        _theme = (ch['theme'] as String?) ?? '';
        _emoji = (ch['emoji'] as String?) ?? '❤️';
        _points = ch['points'] as int;
        _prompt = ch['prompt'] as String;
        _challengeImage = ch['image'] as String?;
        _subnote = (ch['subnote'] as String?) ?? '';
        _secondsLeft = ch['time'] as int;
      });
    });
  }

  void _onOpenRolledCard() {
    final settings = context.read<SettingsController>();
    settings.tap();

    setState(() {
      _currentView = TruthDareView.challenge;
      _isTimerRunning = true;
    });
    _startTimer();
  }

  void _onPausePressed() {
    final settings = context.read<SettingsController>();
    settings.tap();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFFF7EEDC),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(
              top: BorderSide(color: Color(0xFF2E0C1B), width: 1.5),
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
                  color: const Color(0xFF2E0C1B).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Game Paused',
                style: TextStyle(
                  color: Color(0xFF220815),
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Take a breath. No rush, consent comes first.',
                style: TextStyle(
                  color: Color(0xFF7A6F62),
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              GestureDetector(
                onTap: () => Navigator.pop(ctx),
                child: Container(
                  width: double.infinity,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2E0C1B),
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: const Center(
                    child: Text(
                      'Resume Game',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.pop(context);
                },
                child: Container(
                  width: double.infinity,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(
                      color: const Color(0xFF2E0C1B).withValues(alpha: 0.3),
                    ),
                  ),
                  child: const Center(
                    child: Text(
                      'Exit to Menu',
                      style: TextStyle(
                        color: Color(0xFF2E0C1B),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _onEndGame() {
    final settings = context.read<SettingsController>();
    settings.tap();

    showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFFF7EEDC),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            'End Game?',
            style: TextStyle(
              color: Color(0xFF220815),
              fontWeight: FontWeight.w700,
            ),
          ),
          content: const Text(
            'Are you sure you want to wrap up tonight\'s Truth & Dare session?',
            style: TextStyle(
              color: Color(0xFF7A6F62),
              fontSize: 14,
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Keep Playing',
                style: TextStyle(
                  color: Color(0xFF7A6F62),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                _countdownTimer?.cancel();
                final elapsed = max(1, DateTime.now().difference(_sessionStartTime).inMinutes);
                Navigator.pushReplacement(
                  context,
                  luxuryRoute(
                    GameSummaryScreen(
                      turns: _round,
                      totalPoints: _p1Score + _p2Score,
                      timePlayedMinutes: elapsed,
                      player1Name: _p1Score >= _p2Score ? _p1Name : _p2Name,
                      player1Points: max(_p1Score, _p2Score),
                      player2Name: _p1Score >= _p2Score ? _p2Name : _p1Name,
                      player2Points: min(_p1Score, _p2Score),
                    ),
                  ),
                );
              },
              child: const Text(
                'End Game',
                style: TextStyle(
                  color: Color(0xFF351020),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  String _formatTimer(int totalSeconds) {
    final mins = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    final roundStr = _round.toString().padLeft(2, '0');
    final maxRoundStr = _maxRounds.toString().padLeft(2, '0');

    return Scaffold(
      backgroundColor: const Color(0xFFF7EEDC),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    // Top Curved Wine Header Card (Radius 42 on bottom corners)
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: <Color>[
                            Color(0xFF381022),
                            Color(0xFF220815),
                          ],
                        ),
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(42),
                        ),
                      ),
                      child: SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              // Top Bar: Back Chevron, Title "Truth & Dare", Pause Icon
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  GestureDetector(
                                    onTap: () => Navigator.pop(context),
                                    behavior: HitTestBehavior.opaque,
                                    child: const Padding(
                                      padding: EdgeInsets.all(4),
                                      child: CustomPaint(
                                        size: Size(22, 22),
                                        painter: _ChevronLeftPainter(
                                          color: Color(0xFFF7EEDC),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Text(
                                    'Truth & Dare',
                                    style: GoogleFonts.manrope(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: _onPausePressed,
                                    behavior: HitTestBehavior.opaque,
                                    child: const Padding(
                                      padding: EdgeInsets.all(4),
                                      child: CustomPaint(
                                        size: Size(22, 22),
                                        painter: _PauseBarsPainter(
                                          color: Color(0xFFF7EEDC),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 22),

                              // Round & Mode Row: "ROUND 04 / 10" & "● Saath Baithe"
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Text(
                                    'ROUND $roundStr / $maxRoundStr',
                                    style: const TextStyle(
                                      color: Color(0xFFD4AF7A),
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.4,
                                    ),
                                  ),
                                  Row(
                                    children: <Widget>[
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFB39CA6),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      const Text(
                                        'Saath Baithe',
                                        style: TextStyle(
                                          color: Color(0xFFB39CA6),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),

                              const SizedBox(height: 8),

                              // Turn Headline: "Your turn, Aanya"
                              Text(
                                'Your turn, $_activePlayer',
                                style: GoogleFonts.manrope(
                                  color: Colors.white,
                                  fontSize: 27,
                                  fontWeight: FontWeight.w800,
                                  height: 1.15,
                                  letterSpacing: -0.5,
                                ),
                              ),

                              const SizedBox(height: 14),

                              // 10 Progress Dashes
                              Row(
                                children: List<Widget>.generate(_maxRounds, (index) {
                                  final isActive = index < _round;
                                  return Expanded(
                                    child: Container(
                                      margin: EdgeInsets.only(
                                        right: index == _maxRounds - 1 ? 0 : 8,
                                      ),
                                      height: 3.5,
                                      decoration: BoxDecoration(
                                        color: isActive
                                            ? const Color(0xFFE8D393)
                                            : const Color(0xFF5A2A38),
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                  );
                                }),
                              ),

                              const SizedBox(height: 18),

                              // Score Pills Row: Player 1 & Player 2
                              Row(
                                children: <Widget>[
                                  // Player 1 Pill
                                  Expanded(
                                    child: Container(
                                      constraints: const BoxConstraints(minHeight: 40),
                                      padding: const EdgeInsets.symmetric(horizontal: 10),
                                      decoration: BoxDecoration(
                                        color: _activePlayerIndex == 0
                                            ? const Color(0xFFEAD8B1)
                                            : const Color(0xFF2B0C1A),
                                        borderRadius: BorderRadius.circular(20),
                                        border: _activePlayerIndex == 0
                                            ? null
                                            : Border.all(
                                                color: Colors.white.withValues(alpha: 0.15),
                                                width: 1.0,
                                              ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          '$_p1Name • $_p1Score pts',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.manrope(
                                            color: _activePlayerIndex == 0
                                                ? const Color(0xFF351020)
                                                : Colors.white,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            fontFeatures: const [FontFeature.tabularFigures()],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 14),

                                  // Player 2 Pill
                                  Expanded(
                                    child: Container(
                                      constraints: const BoxConstraints(minHeight: 40),
                                      padding: const EdgeInsets.symmetric(horizontal: 10),
                                      decoration: BoxDecoration(
                                        color: _activePlayerIndex == 1
                                            ? const Color(0xFFEAD8B1)
                                            : const Color(0xFF2B0C1A),
                                        borderRadius: BorderRadius.circular(20),
                                        border: _activePlayerIndex == 1
                                            ? null
                                            : Border.all(
                                                color: Colors.white.withValues(alpha: 0.15),
                                                width: 1.0,
                                              ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          '$_p2Name • $_p2Score pts',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.manrope(
                                            color: _activePlayerIndex == 1
                                                ? const Color(0xFF351020)
                                                : Colors.white,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            fontFeatures: const [FontFeature.tabularFigures()],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Cream Section (Dynamic: Challenge Phase or Roll Phase)
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        child: _currentView == TruthDareView.challenge
                            ? KeyedSubtree(
                                key: const ValueKey('challenge_view'),
                                child: _buildChallengeView(),
                              )
                            : KeyedSubtree(
                                key: const ValueKey('roll_view'),
                                child: _buildRollView(),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Challenge Card View (Figma Exact Match to uploaded screenshot)
  Widget _buildChallengeView() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // DARE / TRUTH label & THEME BADGE & POINTS
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _category,
                      style: const TextStyle(
                        color: Color(0xFF351020),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                    if (_theme.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFF351020).withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$_emoji $_theme',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF6B3547),
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '+$_points POINTS',
                style: const TextStyle(
                  color: Color(0xFF6B3547),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Divider Line
          Container(
            height: 1.0,
            width: double.infinity,
            color: const Color(0xFFD9C6BE),
          ),

          // Main Prompt Text or Illustrated Challenge
          if (_challengeImage != null) ...<Widget>[
            const SizedBox(height: 14),
            Center(
              child: Image.asset(
                _challengeImage!,
                width: 250,
                height: 190,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _prompt,
              style: const TextStyle(
                color: Color(0xFF220815),
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
              ),
              textAlign: TextAlign.center,
            ),
            const Spacer(),
          ] else ...<Widget>[
            const SizedBox(height: 24),
            Text(
              _prompt,
              style: GoogleFonts.manrope(
                color: const Color(0xFF220815),
                fontSize: 25,
                fontWeight: FontWeight.w700,
                height: 1.3,
                letterSpacing: -0.4,
              ),
            ),
            const Spacer(),
          ],

          if (_subnote.isNotEmpty) ...<Widget>[
            Text(
              _subnote,
              style: const TextStyle(
                color: Color(0xFF6B3547),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Countdown Timer Pill Container
          Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              color: const Color(0xFFEAE0CE),
              borderRadius: BorderRadius.circular(26),
            ),
            child: Row(
              children: <Widget>[
                // Clock Icon
                const CustomPaint(
                  size: Size(21, 21),
                  painter: _ClockIconPainter(
                    color: Color(0xFF351020),
                  ),
                ),
                const SizedBox(width: 10),

                // Timer text: "00:45"
                Text(
                  _formatTimer(_secondsLeft),
                  style: GoogleFonts.manrope(
                    color: const Color(0xFF351020),
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),

                const SizedBox(width: 8),

                // "Timer running" / "Timer paused"
                Expanded(
                  child: Text(
                    _isTimerRunning ? 'Timer running' : 'Timer paused',
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF7A6F62),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                // Timer Pause / Resume Icon Button
                GestureDetector(
                  onTap: _toggleTimer,
                  behavior: HitTestBehavior.opaque,
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: CustomPaint(
                      size: Size(16, 16),
                      painter: _TimerPausePainter(
                        color: Color(0xFF351020),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Big Pill Button: "Challenge complete" with Gold Checkmark Circle
          TactileTap(
            onTap: _onChallengeComplete,
            child: Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[Color(0xFF421528), Color(0xFF280B17)],
                ),
                borderRadius: BorderRadius.circular(30),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFF351020).withValues(alpha: 0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: <Widget>[
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'Challenge complete',
                      style: GoogleFonts.manrope(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.1,
                      ),
                    ),
                  ),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEAD8B1),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: CustomPaint(
                        size: Size(20, 20),
                        painter: _CheckmarkDarkPainter(
                          color: Color(0xFF351020),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Footer Row: "Skip — no pressure" & "End game"
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Flexible(
                child: GestureDetector(
                  onTap: _onSkip,
                  behavior: HitTestBehavior.opaque,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 4,
                    ),
                    child: Text(
                      'Skip — no pressure',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Color(0xFF7A6F62),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: _onEndGame,
                behavior: HitTestBehavior.opaque,
                child: const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 4,
                  ),
                  child: Text(
                    'End game',
                    style: TextStyle(
                      color: Color(0xFF7A6F62),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: max(26.0, MediaQuery.of(context).padding.bottom + 12)),
        ],
      ),
    );
  }

  /// Roll Dice View (Roll to decide Truth or Dare)
  Widget _buildRollView() {
    final isTruth = _rolledCategory == 'TRUTH';

    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 26, 26, 32),
      child: Column(
        children: <Widget>[
          // Rolled status label
          Text(
            _hasRolledResult
                ? 'YOU ROLLED A $_rolledValue'
                : 'ROLL TO DECIDE YOUR FATE',
            style: const TextStyle(
              color: Color(0xFF7A6F62),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),

          const SizedBox(height: 8),

          // Prompt Headline or Rolled Result Badge
          if (_hasRolledResult) ...<Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: isTruth
                    ? const Color(0xFF351020)
                    : const Color(0xFF8C1D40),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Text(
                isTruth ? 'IT\'S A TRUTH!' : 'IT\'S A DARE!',
                style: const TextStyle(
                  color: Color(0xFFEAD8B1),
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$_emoji $_theme • +$_points pts',
              style: const TextStyle(
                color: Color(0xFF6B3547),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ] else
            Text(
              'Truth or Dare?',
              style: GoogleFonts.bodoniModa(
                color: const Color(0xFF220815),
                fontSize: 32,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
              ),
              textAlign: TextAlign.center,
            ),

          // Mood / Intensity Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _themeFilters.map((theme) {
                final active = _selectedThemeFilter == theme;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () {
                      context.read<SettingsController>().tap();
                      setState(() => _selectedThemeFilter = theme);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? const Color(0xFF351020)
                            : const Color(0xFFEAE0CE),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        theme,
                        style: GoogleFonts.manrope(
                          color: active
                              ? const Color(0xFFEAD8B1)
                              : const Color(0xFF5A3B47),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const Spacer(),

          // Center 3D Dice Sticker
          Center(
            child: TactileTap(
              onTap: _onRollDice,
              pressedScale: 0.93,
              child: FloatingSticker(
                amplitude: 5.0,
                child: RotationTransition(
                  turns: Tween<double>(begin: 0.0, end: 1.0)
                      .animate(CurvedAnimation(
                    parent: _diceAnimController,
                    curve: Curves.easeInOutCubic,
                  )),
                  child: Image.asset(
                    'assets/images/truth_dare_dice.png',
                    width: (MediaQuery.sizeOf(context).height * 0.22).clamp(150.0, 210.0),
                    height: (MediaQuery.sizeOf(context).height * 0.22).clamp(150.0, 210.0),
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),
            ),
          ),

          const Spacer(),

          // Big CTA Pill Button: "Roll Dice" or "Open Truth/Dare Card"
          TactileTap(
            onTap: _hasRolledResult ? _onOpenRolledCard : _onRollDice,
            child: Container(
              height: 60,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[Color(0xFF421528), Color(0xFF280B17)],
                ),
                borderRadius: BorderRadius.circular(30),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFF351020).withValues(alpha: 0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(
                    _hasRolledResult ? Icons.style_rounded : Icons.casino_rounded,
                    size: 18,
                    color: const Color(0xFFEAD8B1),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _hasRolledResult
                        ? (isTruth ? 'Open Truth Card' : 'Open Dare Card')
                        : (_isRolling ? 'Rolling...' : 'Roll Dice'),
                    style: GoogleFonts.manrope(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.1,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Footer: "Roll Again" (when rolled) & "End game"
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              if (_hasRolledResult)
                GestureDetector(
                  onTap: _onRollDice,
                  behavior: HitTestBehavior.opaque,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 4,
                    ),
                    child: Text(
                      'Roll Again',
                      style: TextStyle(
                        color: Color(0xFF351020),
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                )
              else
                const SizedBox.shrink(),
              GestureDetector(
                onTap: _onEndGame,
                behavior: HitTestBehavior.opaque,
                child: const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 4,
                  ),
                  child: Text(
                    'End game',
                    style: TextStyle(
                      color: Color(0xFF7A6F62),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: max(26.0, MediaQuery.of(context).padding.bottom + 12)),
        ],
      ),
    );
  }
}

/// Exact vector painter for Action icon-4.svg (Left Chevron):
/// <svg width="22" height="22" viewBox="0 0 22 22" fill="none" ...>
/// <path d="M12.8333 5.5L7.33325 11L12.8333 16.5" stroke-width="1.8" .../>
class _ChevronLeftPainter extends CustomPainter {
  const _ChevronLeftPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 22.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.8 * scale
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(12.8333 * scale, 5.5 * scale)
      ..lineTo(7.33325 * scale, 11 * scale)
      ..lineTo(12.8333 * scale, 16.5 * scale);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ChevronLeftPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Exact vector painter for Action icon-3.svg (Top Bar Pause Bars):
/// <svg width="22" height="22" viewBox="0 0 22 22" fill="none" ...>
/// <path d="M8.25 4.58334V17.4167M13.75 4.58334V17.4167" stroke-width="1.8" .../>
class _PauseBarsPainter extends CustomPainter {
  const _PauseBarsPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 22.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.8 * scale
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(8.25 * scale, 4.58334 * scale)
      ..lineTo(8.25 * scale, 17.4167 * scale)
      ..moveTo(13.75 * scale, 4.58334 * scale)
      ..lineTo(13.75 * scale, 17.4167 * scale);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _PauseBarsPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Exact vector painter for Action icon.svg (Checkmark in gold circle):
/// <svg width="22" height="22" viewBox="0 0 22 22" fill="none" ...>
/// <path d="M5.5 11L9.16667 14.6666L16.5 7.33331" stroke-width="1.8" .../>
class _CheckmarkDarkPainter extends CustomPainter {
  const _CheckmarkDarkPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 22.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.8 * scale
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(5.5 * scale, 11.0 * scale)
      ..lineTo(9.16667 * scale, 14.6666 * scale)
      ..lineTo(16.5 * scale, 7.33331 * scale);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CheckmarkDarkPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Exact vector painter for Action icon-1.svg (Timer Pause Bars):
/// <svg width="16" height="16" viewBox="0 0 16 16" fill="none" ...>
/// <path d="M6 3.33331V12.6666M10 3.33331V12.6666" stroke-width="1.8" .../>
class _TimerPausePainter extends CustomPainter {
  const _TimerPausePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 16.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.8 * scale
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(6.0 * scale, 3.33331 * scale)
      ..lineTo(6.0 * scale, 12.6666 * scale)
      ..moveTo(10.0 * scale, 3.33331 * scale)
      ..lineTo(10.0 * scale, 12.6666 * scale);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TimerPausePainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Exact vector painter for Action icon-2.svg (Clock Outline & Hands):
/// <svg width="23" height="23" viewBox="0 0 23 23" fill="none" ...>
/// <path d="M19.1666 11.5C..."/>
/// <path d="M11.5 6.70831V11.5L14.375 13.4166".../>
class _ClockIconPainter extends CustomPainter {
  const _ClockIconPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 23.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.8 * scale
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final circlePath = Path()
      ..addOval(Rect.fromCircle(
        center: Offset(11.5 * scale, 11.5 * scale),
        radius: 7.6667 * scale,
      ));

    final handsPath = Path()
      ..moveTo(11.5 * scale, 6.70831 * scale)
      ..lineTo(11.5 * scale, 11.5 * scale)
      ..lineTo(14.375 * scale, 13.4166 * scale);

    canvas.drawPath(circlePath, paint);
    canvas.drawPath(handsPath, paint);
  }

  @override
  bool shouldRepaint(covariant _ClockIconPainter oldDelegate) =>
      oldDelegate.color != color;
}
