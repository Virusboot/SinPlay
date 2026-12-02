import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../data/jenga_positions_data.dart';
import '../state/settings_controller.dart';
import 'game_summary_screen.dart';

enum JengaGameView {
  tower,
  challenge,
}

/// Screen: Jenga Challenge Game Screen (Figma Exact Match)
/// Supports:
/// 1. Tower & Block Picker Phase (Exact match to Figma Tower sticker with number input pill & Pull Block CTA)
/// 2. Active Challenge Phase (Exact match to Figma Dare card with couple kiss illustration, countdown timer & Challenge Complete CTA)
class JengaGameScreen extends StatefulWidget {
  const JengaGameScreen({
    super.key,
    this.isLongDistance = false,
    this.initialView = JengaGameView.tower,
  });

  final bool isLongDistance;
  final JengaGameView initialView;

  @override
  State<JengaGameScreen> createState() => _JengaGameScreenState();
}

class _JengaGameScreenState extends State<JengaGameScreen>
    with SingleTickerProviderStateMixin {
  final Random _rng = Random();
  final Set<int> _pulledNumbers = <int>{};
  late AnimationController _towerAnimController;
  final DateTime _sessionStartTime = DateTime.now();

  late JengaGameView _currentView;

  /// Shuffled mapping of block numbers (1..100) to position indices for this game session.
  /// Re-randomized every time a new game session starts so players can never predict
  /// which position is hidden under any number!
  late final List<int> _sessionBlockMapping;

  int _round = 4;
  final int _maxRounds = 10;
  final int _rolledValue = 5;
  String _activePlayer = 'Aanya';
  int _aanyaScore = 120;
  int _rohanScore = 100;

  int _selectedBlockNumber = 17;
  bool _isPulling = false;

  // Active Challenge specifics
  String _challengeCategory = 'DARE';
  int _challengePoints = 20;
  String _challengePrompt = 'Kiss each other for 2 minutes';
  String? _challengeImage = 'assets/images/couple_kiss_blended.png';

  // Timer specifics
  int _secondsLeft = 45;
  bool _isTimerRunning = true;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _currentView = widget.initialView;
    _towerAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    // Mystery Jenga Shuffle: randomize all 100 positions per game session
    _sessionBlockMapping = List<int>.generate(kJengaPositions.length, (i) => i)..shuffle(_rng);

    if (_currentView == JengaGameView.challenge) {
      _startTimer();
    }
  }

  @override
  void dispose() {
    _stopTimer();
    _towerAnimController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsLeft > 0) {
        setState(() => _secondsLeft--);
      } else {
        timer.cancel();
        setState(() => _isTimerRunning = false);
      }
    });
  }

  void _toggleTimer() {
    final settings = context.read<SettingsController>();
    settings.tap();
    setState(() {
      _isTimerRunning = !_isTimerRunning;
      if (_isTimerRunning) {
        _startTimer();
      } else {
        _countdownTimer?.cancel();
      }
    });
  }

  void _stopTimer() {
    _countdownTimer?.cancel();
    _isTimerRunning = false;
  }

  String _formattedTime() {
    final minutes = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void _onPullBlock() {
    if (_isPulling) return;

    final settings = context.read<SettingsController>();
    settings.thud();

    setState(() => _isPulling = true);
    _towerAnimController.forward(from: 0.0).then((_) {
      if (!mounted) return;
      setState(() {
        _isPulling = false;
        final targetNum = _selectedBlockNumber;
        _pulledNumbers.add(targetNum);

        // Lookup dynamically shuffled position for this block number
        final mappedIndex = (targetNum >= 1 && targetNum <= _sessionBlockMapping.length)
            ? _sessionBlockMapping[targetNum - 1]
            : (targetNum - 1).abs() % kJengaPositions.length;
        final pos = kJengaPositions[mappedIndex];

        _challengeCategory = 'DARE';
        _challengePoints = 20;
        _challengePrompt = '${pos.title} (${pos.hindiTitle})\n\n${pos.instruction}';
        _challengeImage = (targetNum == 17 ||
                pos.tag == 'kiss' ||
                pos.title.toLowerCase().contains('kiss') ||
                pos.instruction.toLowerCase().contains('kiss'))
            ? 'assets/images/couple_kiss_blended.png'
            : null;

        _secondsLeft = pos.timerSeconds;
        _isTimerRunning = true;
        _currentView = JengaGameView.challenge;
      });

      _startTimer();
    });
  }

  void _onCompleteChallenge() {
    final settings = context.read<SettingsController>();
    settings.thud();
    _stopTimer();

    if (_round >= _maxRounds && _activePlayer == 'Rohan') {
      final elapsed = max(1, DateTime.now().difference(_sessionStartTime).inMinutes);
      final finalRohan = _rohanScore + _challengePoints;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(
          builder: (_) => GameSummaryScreen(
            turns: _round,
            totalPoints: _aanyaScore + finalRohan,
            timePlayedMinutes: elapsed,
            player1Name: _aanyaScore >= finalRohan ? 'Aanya' : 'Rohan',
            player1Points: max(_aanyaScore, finalRohan),
            player2Name: _aanyaScore >= finalRohan ? 'Rohan' : 'Aanya',
            player2Points: min(_aanyaScore, finalRohan),
          ),
        ),
      );
      return;
    }

    setState(() {
      if (_activePlayer == 'Aanya') {
        _aanyaScore += _challengePoints;
        _activePlayer = 'Rohan';
      } else {
        _rohanScore += _challengePoints;
        _activePlayer = 'Aanya';
        if (_round < _maxRounds) _round++;
      }
      _selectedBlockNumber = _rng.nextInt(100) + 1;
      _currentView = JengaGameView.tower;
    });
  }

  void _onSkipChallenge() {
    final settings = context.read<SettingsController>();
    settings.tap();
    _stopTimer();

    if (_round >= _maxRounds && _activePlayer == 'Rohan') {
      final elapsed = max(1, DateTime.now().difference(_sessionStartTime).inMinutes);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(
          builder: (_) => GameSummaryScreen(
            turns: _round,
            totalPoints: _aanyaScore + _rohanScore,
            timePlayedMinutes: elapsed,
            player1Name: _aanyaScore >= _rohanScore ? 'Aanya' : 'Rohan',
            player1Points: max(_aanyaScore, _rohanScore),
            player2Name: _aanyaScore >= _rohanScore ? 'Rohan' : 'Aanya',
            player2Points: min(_aanyaScore, _rohanScore),
          ),
        ),
      );
      return;
    }

    setState(() {
      if (_activePlayer == 'Aanya') {
        _activePlayer = 'Rohan';
      } else {
        _activePlayer = 'Aanya';
        if (_round < _maxRounds) _round++;
      }
      _selectedBlockNumber = _rng.nextInt(100) + 1;
      _currentView = JengaGameView.tower;
    });
  }

  void _showNumberPickerDialog() {
    final settings = context.read<SettingsController>();
    settings.tap();

    final controller =
        TextEditingController(text: _selectedBlockNumber.toString());

    showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFFF7EEDC),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            'Choose Block Number',
            style: TextStyle(
              color: Color(0xFF220815),
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Text(
                'Enter any block number between 1 and 100 to pull from the tower:',
                style: TextStyle(
                  color: Color(0xFF7A6F62),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                autofocus: true,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF220815),
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFFEAE0CE),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: Color(0xFF7A6F62),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                final parsed = int.tryParse(controller.text);
                if (parsed != null && parsed >= 1 && parsed <= 100) {
                  setState(() => _selectedBlockNumber = parsed);
                }
                Navigator.pop(ctx);
              },
              child: const Text(
                'Set Number',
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
            'Are you sure you want to wrap up tonight\'s Jenga session?',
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
                _stopTimer();
                final elapsed = max(1, DateTime.now().difference(_sessionStartTime).inMinutes);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => GameSummaryScreen(
                      turns: _round,
                      totalPoints: _aanyaScore + _rohanScore,
                      timePlayedMinutes: elapsed,
                      player1Name: _aanyaScore >= _rohanScore ? 'Aanya' : 'Rohan',
                      player1Points: max(_aanyaScore, _rohanScore),
                      player2Name: _aanyaScore >= _rohanScore ? 'Rohan' : 'Aanya',
                      player2Points: min(_aanyaScore, _rohanScore),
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

  @override
  Widget build(BuildContext context) {
    final roundStr = _round.toString().padLeft(2, '0');
    final maxRoundStr = _maxRounds.toString().padLeft(2, '0');
    final modeLabel =
        widget.isLongDistance ? 'Long Distance' : 'Saath Baithe';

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
                              // Top Bar: Back Chevron, Title "Jenga Challenge", Pause Icon
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  GestureDetector(
                                    onTap: () {
                                      if (_currentView == JengaGameView.challenge) {
                                        setState(() {
                                          _stopTimer();
                                          _currentView = JengaGameView.tower;
                                        });
                                      } else {
                                        Navigator.pop(context);
                                      }
                                    },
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
                                    'Jenga Challenge',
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
                                      Text(
                                        modeLabel,
                                        style: const TextStyle(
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

                              // Score Pills Row: Aanya (Active) & Rohan (Inactive)
                              Row(
                                children: <Widget>[
                                  // Player 1 Pill
                                  Expanded(
                                    child: Container(
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: _activePlayer == 'Aanya'
                                            ? const Color(0xFFEAD8B1)
                                            : const Color(0xFF2B0C1A),
                                        borderRadius: BorderRadius.circular(20),
                                        border: _activePlayer == 'Aanya'
                                            ? null
                                            : Border.all(
                                                color: Colors.white.withValues(alpha: 0.15),
                                                width: 1.0,
                                              ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          'Aanya • $_aanyaScore pts',
                                          style: TextStyle(
                                            color: _activePlayer == 'Aanya'
                                                ? const Color(0xFF351020)
                                                : Colors.white,
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 14),

                                  // Player 2 Pill
                                  Expanded(
                                    child: Container(
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: _activePlayer == 'Rohan'
                                            ? const Color(0xFFEAD8B1)
                                            : const Color(0xFF2B0C1A),
                                        borderRadius: BorderRadius.circular(20),
                                        border: _activePlayer == 'Rohan'
                                            ? null
                                            : Border.all(
                                                color: Colors.white.withValues(alpha: 0.15),
                                                width: 1.0,
                                              ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          'Rohan • $_rohanScore pts',
                                          style: TextStyle(
                                            color: _activePlayer == 'Rohan'
                                                ? const Color(0xFF351020)
                                                : Colors.white,
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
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

                    // Main Body: Switches between Tower View and Active Challenge View
                    Expanded(
                      child: _currentView == JengaGameView.tower
                          ? _buildTowerBody()
                          : _buildChallengeBody(),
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

  /// Phase 1: Tower & Block Picker View
  Widget _buildTowerBody() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 26, 24, 32),
      child: Column(
        children: <Widget>[
          // Rolled value label: "YOU ROLLED A 5"
          Text(
            'YOU ROLLED A $_rolledValue',
            style: const TextStyle(
              color: Color(0xFF7A6F62),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),

          const SizedBox(height: 6),

          // Prompt Headline: "A little courage?"
          const Text(
            'A little courage?',
            style: TextStyle(
              color: Color(0xFF220815),
              fontSize: 24,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 20),

          // Center 3D Jenga Tower Sticker
          Center(
            child: AnimatedBuilder(
              animation: _towerAnimController,
              builder: (context, child) {
                final tilt = sin(_towerAnimController.value * pi * 2) * 0.05;
                return Transform.rotate(
                  angle: tilt,
                  child: child,
                );
              },
              child: Image.asset(
                'assets/images/jenga_tower_sticker.png',
                width: 200,
                height: 250,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
            ),
          ),

          const Spacer(),

          // Number Input Pill: "Write Number 1 to 100 : [ 17 ]"
          GestureDetector(
            onTap: _showNumberPickerDialog,
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 52,
              padding: const EdgeInsets.fromLTRB(18, 5, 6, 5),
              decoration: BoxDecoration(
                color: const Color(0xFFEAE0CE),
                borderRadius: BorderRadius.circular(26),
              ),
              child: Row(
                children: <Widget>[
                  const Expanded(
                    child: Text(
                      'Write Number 1 to 100 :',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Color(0xFF220815),
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.1,
                      ),
                    ),
                  ),
                  Container(
                    width: 108,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7EEDC),
                      borderRadius: BorderRadius.circular(21),
                    ),
                    child: Center(
                      child: Text(
                        '$_selectedBlockNumber',
                        style: const TextStyle(
                          color: Color(0xFF220815),
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Big CTA Pill Button: "Pull block any number"
          GestureDetector(
            onTap: _onPullBlock,
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 60,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF351020),
                borderRadius: BorderRadius.circular(30),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Center(
                child: Text(
                  'Pull block any number',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Right-aligned "End game" footer link
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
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
          ),
          SizedBox(height: max(26.0, MediaQuery.of(context).padding.bottom + 12)),
        ],
      ),
    );
  }

  /// Phase 2: Active Challenge View (Figma Exact Match to Kiss Dare Screen)
  Widget _buildChallengeBody() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // DARE and +20 POINTS header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                _challengeCategory,
                style: const TextStyle(
                  color: Color(0xFF220815),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
              Text(
                '+$_challengePoints POINTS',
                style: const TextStyle(
                  color: Color(0xFF943D61),
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Thin pink separator line
          Container(
            width: double.infinity,
            height: 1.0,
            color: const Color(0xFFE2B8C6).withValues(alpha: 0.8),
          ),

          const SizedBox(height: 14),

          // Couple Kissing illustration
          Center(
            child: Image.asset(
              _challengeImage ?? 'assets/images/couple_kiss_blended.png',
              width: 260,
              height: 210,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
            ),
          ),

          const SizedBox(height: 14),

          // Instruction Text: "Kiss each other for 2 minutes"
          Text(
            _challengePrompt,
            style: const TextStyle(
              color: Color(0xFF685B52),
              fontSize: 18,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.2,
            ),
            textAlign: TextAlign.center,
          ),

          const Spacer(),

          // Timer Pill Container (#EAE0CE)
          GestureDetector(
            onTap: _toggleTimer,
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFEAE0CE),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: <Widget>[
                  const CustomPaint(
                    size: Size(20, 20),
                    painter: _ClockIconPainter(color: Color(0xFF351020)),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _formattedTime(),
                    style: const TextStyle(
                      color: Color(0xFF220815),
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _isTimerRunning ? 'Timer running' : 'Timer paused',
                    style: const TextStyle(
                      color: Color(0xFF7A6F62),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const CustomPaint(
                    size: Size(14, 14),
                    painter: _TimerPausePainter(color: Color(0xFF351020)),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // CTA Pill Button: "Challenge complete" with Circular Gold Checkmark button
          GestureDetector(
            onTap: _onCompleteChallenge,
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFF351020),
                borderRadius: BorderRadius.circular(30),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: <Widget>[
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Text(
                      'Challenge complete',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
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

          // Footer Row: "Skip — no pressure" (left) & "End game" (right)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Flexible(
                child: GestureDetector(
                  onTap: _onSkipChallenge,
                  behavior: HitTestBehavior.opaque,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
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
                  padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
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

/// Exact vector painter for Action icon-4.svg from Untitled_icon (5).zip (Left Chevron):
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

/// Exact vector painter for Action icon-3.svg from Untitled_icon (5).zip (Pause Bars):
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

/// Exact vector painter for Action icon.svg from Untitled_icon (5).zip (Checkmark):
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

/// Exact vector painter for Action icon-1.svg from Untitled_icon (5).zip (Timer Pause Bars):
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

/// Exact vector painter for Action icon-2.svg from Untitled_icon (5).zip (Clock Icon):
/// <svg width="23" height="23" viewBox="0 0 23 23" fill="none" ...>
/// <path d="M19.1666 11.5C...11.5Z" stroke-width="1.8" .../>
/// <path d="M11.5 6.70831V11.5L14.375 13.4166" stroke-width="1.8" .../>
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
