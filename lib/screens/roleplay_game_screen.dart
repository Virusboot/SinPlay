import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/roleplay_data.dart';
import '../state/settings_controller.dart';

enum RoleplayScreenView {
  setup,
  activeStory,
}

/// Screen: Roleplay Game Screen (Figma Exact Match)
/// - Background: #F7EEDC (Cream)
/// - Top curved header: Dark wine gradient (#381022 to #220815) with bottom corner radius 42
/// - Header elements: Back chevron, "Roleplay" title, Pause icon
/// - Round 04 / 10 indicator, "Saath Baithe" / "Long Distance" mode label
/// - "Your turn, Aanya" headline
/// - 10-dash round progress bar (active gold, inactive dark wine)
/// - Score pills: Aanya (active gold cream) & Rohan (inactive dark)
/// - 3D Venetian Masks Sticker: High-res luxury masks with interactive floating/tilt
/// - "Select Role" title
/// - Pill 1: "Select Your Role" with triangle right caret
/// - Pill 2: "Select Your Partner Role" with triangle right caret
/// - CTA Pill Button: "Start Story" with circular gold checkmark icon button
/// - Footer: "End game"
class RoleplayGameScreen extends StatefulWidget {
  const RoleplayGameScreen({
    super.key,
    this.isLongDistance = false,
    this.initialView = RoleplayScreenView.setup,
  });

  final bool isLongDistance;
  final RoleplayScreenView initialView;

  @override
  State<RoleplayGameScreen> createState() => _RoleplayGameScreenState();
}

// Alias for convenience if referenced as RoleplayScreen
typedef RoleplayScreen = RoleplayGameScreen;

class _RoleplayGameScreenState extends State<RoleplayGameScreen>
    with SingleTickerProviderStateMixin {
  late RoleplayScreenView _currentView;
  late AnimationController _maskAnimController;

  int _round = 4;
  final int _maxRounds = 10;
  String _activePlayer = 'Aanya';
  int _aanyaScore = 120;
  int _rohanScore = 100;

  // Selected Roles
  String _myRole = 'Select Your Role';
  String _partnerRole = 'Select Your Partner Role';
  RoleplayStory? _selectedStory;

  // Active Story Act State
  int _currentActIndex = 0;
  Timer? _actTimer;
  int _secondsLeft = 90;
  bool _isTimerRunning = false;

  final List<String> _availableMyRoles = <String>[
    'The Demanding CEO',
    'The Mysterious Stranger',
    'The Charming Professor',
    'The Crown Prince',
    'The Secret Admirer',
    'The Intriguing Artist',
  ];

  final List<String> _availablePartnerRoles = <String>[
    'The Ambitious Executive',
    'The Cocktail Connoisseur',
    'The Rebellious Muse',
    'The Forbidden Student',
    'The Seductive Spy',
    'The Innocent Tourist',
  ];

  @override
  void initState() {
    super.initState();
    _currentView = widget.initialView;
    _maskAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    if (kRoleplayStories.isNotEmpty) {
      _selectedStory = kRoleplayStories.first;
    }
  }

  @override
  void dispose() {
    _actTimer?.cancel();
    _maskAnimController.dispose();
    super.dispose();
  }

  void _startStory() {
    final settings = context.read<SettingsController>();
    settings.thud();

    // Default roles if unselected
    if (_myRole == 'Select Your Role') {
      _myRole = 'The Demanding CEO';
    }
    if (_partnerRole == 'Select Your Partner Role') {
      _partnerRole = 'The Ambitious Executive';
    }

    setState(() {
      _currentView = RoleplayScreenView.activeStory;
      _currentActIndex = 0;
      _secondsLeft = _selectedStory?.acts.isNotEmpty == true
          ? _selectedStory!.acts[0].durationSeconds
          : 90;
      _isTimerRunning = true;
    });

    _startActTimer();
  }

  void _startActTimer() {
    _actTimer?.cancel();
    _actTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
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

  void _toggleActTimer() {
    final settings = context.read<SettingsController>();
    settings.tap();

    setState(() {
      _isTimerRunning = !_isTimerRunning;
      if (_isTimerRunning) {
        _startActTimer();
      } else {
        _actTimer?.cancel();
      }
    });
  }

  void _nextActOrFinish() {
    final settings = context.read<SettingsController>();
    settings.thud();

    final acts = _selectedStory?.acts ?? <RoleplayAct>[];
    if (_currentActIndex < acts.length - 1) {
      setState(() {
        _currentActIndex++;
        _secondsLeft = acts[_currentActIndex].durationSeconds;
        _isTimerRunning = true;
      });
      _startActTimer();
    } else {
      _actTimer?.cancel();
      setState(() {
        if (_activePlayer == 'Aanya') {
          _aanyaScore += 30;
          _activePlayer = 'Rohan';
        } else {
          _rohanScore += 30;
          _activePlayer = 'Aanya';
          if (_round < _maxRounds) _round++;
        }
        _currentView = RoleplayScreenView.setup;
      });
    }
  }

  void _showRolePicker({required bool isMyRole}) {
    final settings = context.read<SettingsController>();
    settings.tap();

    final roles = isMyRole ? _availableMyRoles : _availablePartnerRoles;
    final title = isMyRole ? 'Choose Your Character' : 'Choose Partner Character';

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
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
              const SizedBox(height: 18),
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF220815),
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Step into a bold new dynamic for tonight’s intimate fantasy.',
                style: TextStyle(
                  color: Color(0xFF7A6F62),
                  fontSize: 13,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ...roles.map((role) {
                final isSelected = isMyRole ? (_myRole == role) : (_partnerRole == role);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        if (isMyRole) {
                          _myRole = role;
                        } else {
                          _partnerRole = role;
                        }
                      });
                      Navigator.pop(ctx);
                    },
                    child: Container(
                      width: double.infinity,
                      height: 52,
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFFEAD8B1) : const Color(0xFFEAE0CE),
                        borderRadius: BorderRadius.circular(26),
                        border: isSelected
                            ? Border.all(color: const Color(0xFF351020), width: 1.5)
                            : null,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            role,
                            style: TextStyle(
                              color: const Color(0xFF220815),
                              fontSize: 15,
                              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                            ),
                          ),
                          if (isSelected)
                            const CustomPaint(
                              size: Size(18, 18),
                              painter: _CheckmarkDarkPainter(color: Color(0xFF351020)),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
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
            'Are you sure you want to wrap up tonight\'s Roleplay session?',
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
    final modeLabel = widget.isLongDistance ? 'Long Distance' : 'Saath Baithe';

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
                      // Top Bar: Back Chevron, Title "Roleplay", Pause Icon
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          GestureDetector(
                            onTap: () {
                              if (_currentView == RoleplayScreenView.activeStory) {
                                setState(() {
                                  _actTimer?.cancel();
                                  _currentView = RoleplayScreenView.setup;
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
                          const Text(
                            'Roleplay',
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

            // Main Body: Setup Screen or Active Scene
            if (_currentView == RoleplayScreenView.setup)
              _buildSetupBody()
            else
              _buildActiveStoryBody(),
          ],
        ),
      ),
    );
  }

  /// Setup View matching Figma screenshot 100%
  Widget _buildSetupBody() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // 3D Venetian Masks Sticker
          Center(
            child: AnimatedBuilder(
              animation: _maskAnimController,
              builder: (context, child) {
                final floatOffset = sin(_maskAnimController.value * pi * 2) * 4.0;
                return Transform.translate(
                  offset: Offset(0, floatOffset),
                  child: child,
                );
              },
              child: Image.asset(
                'assets/images/roleplay_masks_sticker.png',
                width: 250,
                height: 220,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
            ),
          ),

          const SizedBox(height: 18),

          // "Select Role" Title
          const Text(
            'Select Role',
            style: TextStyle(
              color: Color(0xFF220815),
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),

          const SizedBox(height: 14),

          // Pill 1: "Select Your Role"
          GestureDetector(
            onTap: () => _showRolePicker(isMyRole: true),
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: const Color(0xFFEAE0CE),
                borderRadius: BorderRadius.circular(26),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      _myRole,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF351020),
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.1,
                      ),
                    ),
                  ),
                  const CustomPaint(
                    size: Size(16, 16),
                    painter: _TriangleCaretPainter(
                      color: Color(0xFF351020),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Pill 2: "Select Your Partner Role"
          GestureDetector(
            onTap: () => _showRolePicker(isMyRole: false),
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: const Color(0xFFEAE0CE),
                borderRadius: BorderRadius.circular(26),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      _partnerRole,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF351020),
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.1,
                      ),
                    ),
                  ),
                  const CustomPaint(
                    size: Size(16, 16),
                    painter: _TriangleCaretPainter(
                      color: Color(0xFF351020),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // CTA Pill Button: "Start Story" with circular gold checkmark badge
          GestureDetector(
            onTap: _startStory,
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 64,
              padding: const EdgeInsets.symmetric(horizontal: 10),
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
              child: Row(
                children: <Widget>[
                  const SizedBox(width: 18),
                  const Expanded(
                    child: Text(
                      'Start Story',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  Container(
                    width: 46,
                    height: 46,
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

          // Right-aligned "End game" footer link
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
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
          ),
        ],
      ),
    );
  }

  /// Active Act View when Story is Playing
  Widget _buildActiveStoryBody() {
    final story = _selectedStory;
    final acts = story?.acts ?? <RoleplayAct>[];
    final currentAct = _currentActIndex < acts.length ? acts[_currentActIndex] : null;

    final minutes = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsLeft % 60).toString().padLeft(2, '0');
    final timeStr = '$minutes:$seconds';

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Act Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'ACT ${_currentActIndex + 1} OF ${acts.length}',
                style: const TextStyle(
                  color: Color(0xFF220815),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
              const Text(
                '+30 POINTS',
                style: TextStyle(
                  color: Color(0xFF943D61),
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Thin Pink Line
          Container(
            width: double.infinity,
            height: 1.0,
            color: const Color(0xFFE2B8C6).withValues(alpha: 0.8),
          ),

          const SizedBox(height: 16),

          // Act Title & Atmosphere
          Text(
            currentAct?.title ?? 'Sensual Tension',
            style: const TextStyle(
              color: Color(0xFF220815),
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 6),

          Text(
            currentAct?.atmosphere ?? 'The door is locked, rain strikes the window panes.',
            style: const TextStyle(
              color: Color(0xFF7A6F62),
              fontSize: 13,
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 18),

          // Dialogue Card 1: My Role
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFCF6),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFEAE0CE)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '$_activePlayer ($_myRole)',
                  style: const TextStyle(
                    color: Color(0xFF351020),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '"${currentAct?.char1Line ?? "You know why you're here tonight..."}"',
                  style: const TextStyle(
                    color: Color(0xFF220815),
                    fontSize: 14.5,
                    fontStyle: FontStyle.italic,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Dialogue Card 2: Partner Role
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFCF6),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFEAE0CE)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Partner ($_partnerRole)',
                  style: const TextStyle(
                    color: Color(0xFF6B3547),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '"${currentAct?.char2Line ?? "Make me understand, don't hold back."}"',
                  style: const TextStyle(
                    color: Color(0xFF220815),
                    fontSize: 14.5,
                    fontStyle: FontStyle.italic,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Physical Action Command Box
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFEAE0CE),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: <Widget>[
                const Icon(Icons.touch_app_rounded, color: Color(0xFF351020), size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    currentAct?.actionCommand ?? 'Slowly step closer and maintain unbreakable eye contact.',
                    style: const TextStyle(
                      color: Color(0xFF351020),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Timer Pill
          GestureDetector(
            onTap: _toggleActTimer,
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
                    timeStr,
                    style: const TextStyle(
                      color: Color(0xFF220815),
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _isTimerRunning ? 'Scene active' : 'Scene paused',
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

          // Next Act / Complete CTA Button
          GestureDetector(
            onTap: _nextActOrFinish,
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 64,
              padding: const EdgeInsets.symmetric(horizontal: 10),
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
              child: Row(
                children: <Widget>[
                  const SizedBox(width: 18),
                  Expanded(
                    child: Text(
                      _currentActIndex < acts.length - 1 ? 'Next Act' : 'Complete Scene',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  Container(
                    width: 46,
                    height: 46,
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
        ],
      ),
    );
  }
}

/// Exact vector painter for Action icon-3.svg from Untitled_icon.zip (Left Chevron):
/// <svg width="22" height="22" viewBox="0 0 22 22" fill="none" ...>
/// <path d="M12.8335 5.5L7.3335 11L12.8335 16.5" stroke-width="1.8" .../>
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
      ..moveTo(12.8335 * scale, 5.5 * scale)
      ..lineTo(7.3335 * scale, 11 * scale)
      ..lineTo(12.8335 * scale, 16.5 * scale);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ChevronLeftPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Exact vector painter for Action icon-2.svg from Untitled_icon.zip (Pause Bars):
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

/// Exact vector painter for Action icon-1.svg from Untitled_icon.zip (Right Triangle Caret):
/// <svg width="16" height="16" viewBox="0 0 16 16" fill="none" ...>
/// <path d="M5.3335 3.33331L12.6668 7.99998L5.3335 12.6666V3.33331Z" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" stroke="#351020"/>
class _TriangleCaretPainter extends CustomPainter {
  const _TriangleCaretPainter({required this.color});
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
      ..moveTo(5.3335 * scale, 3.33331 * scale)
      ..lineTo(12.6668 * scale, 7.99998 * scale)
      ..lineTo(5.3335 * scale, 12.6666 * scale)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TriangleCaretPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Exact vector painter for Action icon.svg from Untitled_icon.zip (Checkmark):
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

/// Vector Painter for Timer Clock Icon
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

/// Vector Painter for Timer Pause Icon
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
