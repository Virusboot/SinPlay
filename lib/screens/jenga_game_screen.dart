import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/jenga_positions_data.dart';
import '../state/settings_controller.dart';
import '../widgets/telegram_call_banner.dart';

/// Screen: Jenga Challenge Game Screen (Figma Exact Match)
/// - Background: #F7EEDC (Cream)
/// - Top curved header: Dark wine gradient (#381022 to #220815) with bottom corner radius 42
/// - Header elements: Back chevron, "Jenga Challenge" title, Pause icon
/// - Round 04 / 10 indicator, "Saath Baithe" / "Long Distance" mode label
/// - "Your turn, Aanya" headline
/// - 10-dash round progress bar (active gold, inactive dark wine)
/// - Score pills: Aanya (active gold cream) & Rohan (inactive dark)
/// - Center prompt: "YOU ROLLED A 5", "A little courage?"
/// - 3D Jenga Tower Sticker: high-res 3D glossy blocks tower with block pulling out
/// - Number input pill: "Write Number 1 to 100 :" with cream number badge "17"
/// - CTA Pill Button: "Pull block any number"
/// - Right-aligned footer: "End game"
class JengaGameScreen extends StatefulWidget {
  const JengaGameScreen({
    super.key,
    this.isLongDistance = false,
  });

  final bool isLongDistance;

  @override
  State<JengaGameScreen> createState() => _JengaGameScreenState();
}

class _JengaGameScreenState extends State<JengaGameScreen>
    with SingleTickerProviderStateMixin {
  final Random _rng = Random();
  final Set<int> _pulledNumbers = <int>{};
  late AnimationController _towerAnimController;

  int _round = 4;
  final int _maxRounds = 10;
  final int _rolledValue = 5;
  String _activePlayer = 'Aanya';
  int _aanyaScore = 120;
  int _rohanScore = 100;

  int _selectedBlockNumber = 17;
  bool _isPulling = false;

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _towerAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _towerAnimController.dispose();
    super.dispose();
  }

  void _onPullBlock() {
    if (_isPulling) return;

    final settings = context.read<SettingsController>();
    settings.thud();

    setState(() => _isPulling = true);
    _towerAnimController.forward(from: 0.0).then((_) {
      if (!mounted) return;
      setState(() => _isPulling = false);

      final targetNum = _selectedBlockNumber;
      _pulledNumbers.add(targetNum);

      final pos = kJengaPositions.firstWhere(
        (p) => p.number == targetNum,
        orElse: () => kJengaPositions[(targetNum - 1) % kJengaPositions.length],
      );

      _showPositionModal(pos);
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

  void _showPositionModal(JengaPosition pos) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.84,
              decoration: const BoxDecoration(
                color: Color(0xFFF7EEDC),
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                border: Border(
                  top: BorderSide(color: Color(0xFF2E0C1B), width: 1.5),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
              child: Column(
                children: <Widget>[
                  // Drag Handle
                  Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2E0C1B).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Top Header: Number & Category Badge
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAD8B1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Block #${pos.number}',
                          style: const TextStyle(
                            color: Color(0xFF351020),
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAE0CE),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Level ${pos.intensity} • ${pos.category}',
                          style: const TextStyle(
                            color: Color(0xFF6B3547),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Position Title
                  Text(
                    pos.title,
                    style: const TextStyle(
                      color: Color(0xFF220815),
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 10),

                  // Hindi Title
                  Text(
                    pos.hindiTitle,
                    style: const TextStyle(
                      color: Color(0xFF6B3547),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 18),

                  // Instruction Card
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFCF6),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFE8DFD0)),
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const Text(
                              'HOW TO PLAY',
                              style: TextStyle(
                                color: Color(0xFF8A7E72),
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              pos.instruction,
                              style: const TextStyle(
                                color: Color(0xFF220815),
                                fontSize: 14.5,
                                height: 1.45,
                              ),
                            ),
                            if (widget.isLongDistance) ...<Widget>[
                              const SizedBox(height: 16),
                              const TelegramCallBanner(compact: true),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Action Buttons
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Navigator.pop(modalCtx),
                          child: Container(
                            height: 52,
                            decoration: BoxDecoration(
                              color: const Color(0xFFEAE0CE),
                              borderRadius: BorderRadius.circular(26),
                            ),
                            child: const Center(
                              child: Text(
                                'Pass',
                                style: TextStyle(
                                  color: Color(0xFF7A6F62),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            context.read<SettingsController>().thud();
                            setState(() {
                              if (_activePlayer == 'Aanya') {
                                _aanyaScore += 15;
                                _activePlayer = 'Rohan';
                              } else {
                                _rohanScore += 15;
                                _activePlayer = 'Aanya';
                                if (_round < _maxRounds) _round++;
                              }
                              _selectedBlockNumber = _rng.nextInt(100) + 1;
                            });
                            Navigator.pop(modalCtx);
                          },
                          child: Container(
                            height: 52,
                            decoration: BoxDecoration(
                              color: const Color(0xFF351020),
                              borderRadius: BorderRadius.circular(26),
                            ),
                            child: const Center(
                              child: Text(
                                'Done (+15 pts)',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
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
                      // Top Bar: Back Chevron, Title "Jenga Challenge", Pause Icon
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
                            'Jenga Challenge',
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
                        final tilt =
                            sin(_towerAnimController.value * pi * 2) * 0.05;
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

                  const SizedBox(height: 24),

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
                      height: 64,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFF351020),
                        borderRadius: BorderRadius.circular(32),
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Exact vector painter for Action icon-1.svg from Untitled_icon (4).zip (Left Chevron):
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

/// Exact vector painter for Action icon.svg from Untitled_icon (4).zip (Pause Bars):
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
