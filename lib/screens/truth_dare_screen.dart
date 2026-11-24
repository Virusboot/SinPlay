import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/settings_controller.dart';

/// Screen: Truth & Dare Game Screen (Figma Exact Match)
/// - Background: #F7EEDC (Cream)
/// - Top curved header: Dark wine gradient (#381022 to #220815) with bottom corner radius 42
/// - Header elements: Back chevron, "Truth & Dare" title, Pause icon
/// - Round 04 / 10 indicator, "Saath Baithe" mode label
/// - "Your turn, Aanya" headline
/// - 10-dash round progress bar (active gold, inactive dark wine)
/// - Score pills: Aanya (active gold cream) & Rohan (inactive dark)
/// - Center prompt: "YOU ROLLED A 5", "A little courage?"
/// - 3D Dice Sticker: high-res 3D red and gold dice with constellation stars
/// - CTA Pill Button: "Roll Again" with refresh circular icon
/// - Right-aligned footer: "End game"
class TruthDareScreen extends StatefulWidget {
  const TruthDareScreen({super.key});

  @override
  State<TruthDareScreen> createState() => _TruthDareScreenState();
}

class _TruthDareScreenState extends State<TruthDareScreen>
    with SingleTickerProviderStateMixin {
  final Random _rng = Random();
  late AnimationController _diceAnimController;

  int _round = 4;
  final int _maxRounds = 10;
  int _rolledValue = 5;
  String _activePlayer = 'Aanya';
  int _aanyaScore = 120;
  int _rohanScore = 100;

  final List<String> _couragePrompts = <String>[
    'A little courage?',
    'Whisper a secret confession.',
    'Tell the story of our best night.',
    'Hold eye contact for 30 seconds.',
    'Share your wild curiosity.',
    'Give a tender slow kiss.',
  ];

  late String _currentPrompt;
  bool _isRolling = false;

  @override
  void initState() {
    super.initState();
    _currentPrompt = _couragePrompts[0];
    _diceAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
  }

  @override
  void dispose() {
    _diceAnimController.dispose();
    super.dispose();
  }

  void _onRollAgain() {
    if (_isRolling) return;

    final settings = context.read<SettingsController>();
    settings.thud();

    setState(() => _isRolling = true);
    _diceAnimController.forward(from: 0.0).then((_) {
      if (!mounted) return;
      setState(() {
        _isRolling = false;
        _rolledValue = _rng.nextInt(6) + 1;
        _currentPrompt =
            _couragePrompts[_rng.nextInt(_couragePrompts.length)];
        if (_activePlayer == 'Aanya') {
          _aanyaScore += 10;
          _activePlayer = 'Rohan';
        } else {
          _rohanScore += 10;
          _activePlayer = 'Aanya';
          if (_round < _maxRounds) _round++;
        }
      });
    });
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
                Navigator.pop(context);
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

    return Scaffold(
      backgroundColor: const Color(0xFFF7EEDC),
      body: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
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
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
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
                          const Text(
                            'Truth & Dare',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.1,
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
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                          letterSpacing: -0.3,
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

            // Cream Section
            Padding(
              padding: const EdgeInsets.fromLTRB(26, 26, 26, 32),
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
                  Text(
                    _currentPrompt,
                    style: const TextStyle(
                      color: Color(0xFF220815),
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 36),

                  // Center 3D Dice Sticker
                  Center(
                    child: RotationTransition(
                      turns: Tween<double>(begin: 0.0, end: 1.0)
                          .animate(CurvedAnimation(
                        parent: _diceAnimController,
                        curve: Curves.easeInOutCubic,
                      )),
                      child: Image.asset(
                        'assets/images/truth_dare_dice.png',
                        width: 220,
                        height: 220,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                      ),
                    ),
                  ),

                  const SizedBox(height: 48),

                  // Big CTA Pill Button: "Roll Again"
                  GestureDetector(
                    onTap: _onRollAgain,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      height: 62,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFF351020),
                        borderRadius: BorderRadius.circular(31),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.16),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          CustomPaint(
                            size: Size(16, 16),
                            painter: _RollAgainIconPainter(
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Roll Again',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Right-aligned "End game" link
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Exact vector painter for Action icon-2.svg (Left Chevron):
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

/// Exact vector painter for Action icon-1.svg (Pause Bars):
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

/// Exact vector painter for Action icon.svg (Circular Roll Again Arrow):
/// <svg width="16" height="16" viewBox="0 0 16 16" fill="none" ...>
/// <path d="M13.3334 4.66667V7.60278M13.3334 7.60278V8M10 8H13.3334..."/>
class _RollAgainIconPainter extends CustomPainter {
  const _RollAgainIconPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 16.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.8 * s
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(13.3334 * s, 4.66667 * s)
      ..lineTo(13.3334 * s, 7.60278 * s)
      ..moveTo(10.0 * s, 8.0 * s)
      ..lineTo(13.3334 * s, 8.0 * s)
      ..cubicTo(
        13.2918 * s,
        6.48655 * s,
        12.9004 * s,
        5.40772 * s,
        12.2093 * s,
        4.52164 * s,
      )
      ..cubicTo(
        11.4366 * s,
        3.5308 * s,
        10.3389 * s,
        2.84461 * s,
        9.10963 * s,
        2.58406 * s,
      )
      ..cubicTo(
        7.8804 * s,
        2.32352 * s,
        6.59866 * s,
        2.50535 * s,
        5.4904 * s,
        3.09749 * s,
      )
      ..cubicTo(
        4.38213 * s,
        3.68964 * s,
        3.51853 * s,
        4.65407 * s,
        3.05187 * s,
        5.82073 * s,
      )
      ..cubicTo(
        2.5852 * s,
        6.98739 * s,
        2.54544 * s,
        8.28136 * s,
        2.9396 * s,
        9.47448 * s,
      )
      ..cubicTo(
        3.33376 * s,
        10.6676 * s,
        4.13652 * s,
        11.6832 * s,
        5.20634 * s,
        12.3423 * s,
      )
      ..cubicTo(
        6.27615 * s,
        13.0014 * s,
        7.54432 * s,
        13.2615 * s,
        8.78722 * s,
        13.077 * s,
      )
      ..cubicTo(
        10.0301 * s,
        12.8924 * s,
        11.1679 * s,
        12.2749 * s,
        12.0 * s,
        11.3333 * s,
      );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _RollAgainIconPainter oldDelegate) =>
      oldDelegate.color != color;
}
