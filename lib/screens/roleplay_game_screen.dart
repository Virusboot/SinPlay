import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../data/roleplay_data.dart';
import '../state/settings_controller.dart';
import 'game_summary_screen.dart';

enum RoleplayScreenView {
  setup,
  storyPlay,
}

/// Screen: Roleplay Game Screen (Figma Exact Match)
/// Supports:
/// 1. Role Selection Setup Phase (Exact match to 3D masks sticker, role pills & Start Story CTA)
/// 2. Story Play Phase (Exact match to Doctor/Nurse role header, intimate couple script, 02:00 timer pill & Finish Story CTA)
class RoleplayGameScreen extends StatefulWidget {
  const RoleplayGameScreen({
    super.key,
    this.isLongDistance = false,
    this.initialView = RoleplayScreenView.storyPlay,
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
  final DateTime _sessionStartTime = DateTime.now();

  int _round = 4;
  final int _maxRounds = 10;
  String _activePlayer = 'Aanya';
  int _aanyaScore = 120;
  int _rohanScore = 100;

  // Selected Roles (defaults to Doctor & Nurse as in Figma screenshot)
  String _myRole = 'Doctor';
  String _partnerRole = 'Nurse';
  RoleplayStory? _selectedStory;
  String? _currentStoryTitle;
  String _storyScriptPrompt =
      'The clinic is completely quiet after hours. The lights are dimmed, and you both know tonight has nothing to do with medicine.\n\nStep closer, whisper what you need, and don’t break eye contact.';

  // Story Play Timer State (2:00 = 120 seconds)
  int _secondsLeft = 120;
  bool _isTimerRunning = false;
  Timer? _storyTimer;

  late final List<String> _availableMyRoles;
  late final List<String> _availablePartnerRoles;

  @override
  void initState() {
    super.initState();
    _currentView = widget.initialView;
    _maskAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    final r1Set = <String>{'Doctor'};
    final r2Set = <String>{'Nurse'};
    for (final s in kCoupleRoleplayStories) {
      r1Set.add(s.role1);
      r2Set.add(s.role2);
    }
    _availableMyRoles = r1Set.toList();
    _availablePartnerRoles = r2Set.toList();
  }

  @override
  void dispose() {
    _storyTimer?.cancel();
    _maskAnimController.dispose();
    super.dispose();
  }

  void _onStartStoryFromSetup() {
    final settings = context.read<SettingsController>();
    settings.thud();

    setState(() {
      if (_selectedStory != null) {
        _myRole = _selectedStory!.role1;
        _partnerRole = _selectedStory!.role2;
        _currentStoryTitle = '${_selectedStory!.number}. ${_selectedStory!.title} • ${_selectedStory!.category}';
        _storyScriptPrompt = _selectedStory!.fullScript;
        _secondsLeft = _selectedStory!.timerSeconds;
      }
      _currentView = RoleplayScreenView.storyPlay;
      _isTimerRunning = false;
    });
  }

  void _toggleStoryTimer() {
    final settings = context.read<SettingsController>();
    settings.tap();

    setState(() {
      _isTimerRunning = !_isTimerRunning;
      if (_isTimerRunning) {
        _storyTimer?.cancel();
        _storyTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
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
      } else {
        _storyTimer?.cancel();
      }
    });
  }

  void _onFinishStory() {
    final settings = context.read<SettingsController>();
    settings.thud();
    _storyTimer?.cancel();

    if (_round >= _maxRounds && _activePlayer == 'Rohan') {
      final elapsed = max(1, DateTime.now().difference(_sessionStartTime).inMinutes);
      final finalRohan = _rohanScore + 30;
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
        _aanyaScore += 30;
        _activePlayer = 'Rohan';
      } else {
        _rohanScore += 30;
        _activePlayer = 'Aanya';
        if (_round < _maxRounds) _round++;
      }
      final nextStory = kCoupleRoleplayStories[Random().nextInt(kCoupleRoleplayStories.length)];
      _selectedStory = nextStory;
      _myRole = nextStory.role1;
      _partnerRole = nextStory.role2;
      _currentStoryTitle = '${nextStory.number}. ${nextStory.title} • ${nextStory.category}';
      _storyScriptPrompt = nextStory.fullScript;
      _secondsLeft = nextStory.timerSeconds;
      _isTimerRunning = false;
      _currentView = RoleplayScreenView.setup;
    });
  }

  void _onSkipStory() {
    final settings = context.read<SettingsController>();
    settings.tap();
    _storyTimer?.cancel();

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
      final nextStory = kCoupleRoleplayStories[Random().nextInt(kCoupleRoleplayStories.length)];
      _selectedStory = nextStory;
      _myRole = nextStory.role1;
      _partnerRole = nextStory.role2;
      _currentStoryTitle = '${nextStory.number}. ${nextStory.title} • ${nextStory.category}';
      _storyScriptPrompt = nextStory.fullScript;
      _secondsLeft = nextStory.timerSeconds;
      _isTimerRunning = false;
      _currentView = RoleplayScreenView.setup;
    });
  }

  String _formattedTimer() {
    final minutes = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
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
          height: MediaQuery.of(context).size.height * 0.72,
          decoration: const BoxDecoration(
            color: Color(0xFFF7EEDC),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(
              top: BorderSide(color: Color(0xFF2E0C1B), width: 1.5),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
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
              const SizedBox(height: 18),
              Expanded(
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  itemCount: roles.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, index) {
                    final role = roles[index];
                    final isSelected = isMyRole ? (_myRole == role) : (_partnerRole == role);
                    return GestureDetector(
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
                            Expanded(
                              child: Text(
                                role,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: const Color(0xFF220815),
                                  fontSize: 15,
                                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                ),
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
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showStoryPicker() {
    final settings = context.read<SettingsController>();
    settings.tap();

    String selectedCategory = 'All';
    final categories = <String>[
      'All',
      'Romantic & Passionate',
      'Dark & Mysterious',
      'Wild & Bold Chemistry',
      'Flirty & Intimate Roleplay',
      'Dark Romance & Power Dynamics',
    ];

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredStories = selectedCategory == 'All'
                ? kCoupleRoleplayStories
                : kCoupleRoleplayStories.where((s) => s.category == selectedCategory).toList();

            return Container(
              height: MediaQuery.of(context).size.height * 0.82,
              decoration: const BoxDecoration(
                color: Color(0xFFF7EEDC),
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                border: Border(
                  top: BorderSide(color: Color(0xFF2E0C1B), width: 1.5),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2E0C1B).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Choose Story',
                        style: TextStyle(
                          color: Color(0xFF220815),
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          final rnd = kCoupleRoleplayStories[Random().nextInt(kCoupleRoleplayStories.length)];
                          setState(() {
                            _selectedStory = rnd;
                            _myRole = rnd.role1;
                            _partnerRole = rnd.role2;
                            _currentStoryTitle = '${rnd.number}. ${rnd.title} • ${rnd.category}';
                            _storyScriptPrompt = rnd.fullScript;
                            _secondsLeft = rnd.timerSeconds;
                          });
                          Navigator.pop(ctx);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF351020),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Text(
                            '🎲 Random',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: categories.map((cat) {
                        final isSel = cat == selectedCategory;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(
                              cat,
                              style: TextStyle(
                                color: isSel ? Colors.white : const Color(0xFF351020),
                                fontSize: 12,
                                fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                              ),
                            ),
                            selected: isSel,
                            selectedColor: const Color(0xFF351020),
                            backgroundColor: const Color(0xFFEAE0CE),
                            showCheckmark: false,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide.none,
                            ),
                            onSelected: (_) {
                              setModalState(() => selectedCategory = cat);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      itemCount: filteredStories.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, index) {
                        final story = filteredStories[index];
                        final isSelected = _selectedStory?.number == story.number;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedStory = story;
                              _myRole = story.role1;
                              _partnerRole = story.role2;
                              _currentStoryTitle = '${story.number}. ${story.title} • ${story.category}';
                              _storyScriptPrompt = story.fullScript;
                              _secondsLeft = story.timerSeconds;
                            });
                            Navigator.pop(ctx);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: isSelected ? const Color(0xFFEAD8B1) : const Color(0xFFEAE0CE),
                              borderRadius: BorderRadius.circular(16),
                              border: isSelected
                                  ? Border.all(color: const Color(0xFF351020), width: 1.5)
                                  : null,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF351020),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        '#${story.number}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        story.title,
                                        style: const TextStyle(
                                          color: Color(0xFF220815),
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  story.tagline,
                                  style: const TextStyle(
                                    color: Color(0xFF685B52),
                                    fontSize: 12.5,
                                    height: 1.3,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Text(
                                      '${story.role1}  &  ${story.role2}',
                                      style: const TextStyle(
                                        color: Color(0xFF943D61),
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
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
                _storyTimer?.cancel();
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
    final modeLabel = widget.isLongDistance ? 'Long Distance' : 'Saath Baithe';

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
                              // Top Bar: Back Chevron, Title "Roleplay", Pause Icon
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  GestureDetector(
                                    onTap: () {
                                      if (_currentView == RoleplayScreenView.storyPlay) {
                                        setState(() {
                                          _storyTimer?.cancel();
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
                                  Text(
                                    'Roleplay',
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

                    // Main Body: Switches between Setup Screen and Story Play Screen
                    Expanded(
                      child: _currentView == RoleplayScreenView.setup
                          ? _buildSetupBody()
                          : _buildStoryPlayBody(),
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

  /// Phase 1: Setup View matching Figma screenshot 100%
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

          const SizedBox(height: 12),

          // Pill 3: "Choose Story (100 Stories)"
          GestureDetector(
            onTap: _showStoryPicker,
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
                      _selectedStory != null
                          ? '#${_selectedStory!.number} ${_selectedStory!.title}'
                          : 'Choose Story (100 Stories)',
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
                  const Icon(
                    Icons.auto_awesome,
                    size: 16,
                    color: Color(0xFF351020),
                  ),
                ],
              ),
            ),
          ),

          const Spacer(),

          // CTA Pill Button: "Start Story" with circular gold checkmark badge
          GestureDetector(
            onTap: _onStartStoryFromSetup,
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 8),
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
          SizedBox(height: max(26.0, MediaQuery.of(context).padding.bottom + 12)),
        ],
      ),
    );
  }

  /// Phase 2: Story Play View matching Figma screenshot 100%
  /// Shows Doctor / Nurse role header, pink line, rich romantic roleplay scene, timer pill & Finish story CTA
  Widget _buildStoryPlayBody() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Top Roles Row (Doctor on left, Nurse on right)
          GestureDetector(
            onTap: () {
              setState(() => _currentView = RoleplayScreenView.setup);
            },
            behavior: HitTestBehavior.opaque,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  _myRole,
                  style: const TextStyle(
                    color: Color(0xFF220815),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.1,
                  ),
                ),
                Text(
                  _partnerRole,
                  style: const TextStyle(
                    color: Color(0xFF6B3547),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.1,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Thin Pink Separator Line
          Container(
            width: double.infinity,
            height: 1.0,
            color: const Color(0xFFCD91A0).withValues(alpha: 0.8),
          ),

          const SizedBox(height: 20),

          // Story Text Prompt in Scrollable Area
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (_currentStoryTitle != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF351020),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _currentStoryTitle!,
                        style: const TextStyle(
                          color: Color(0xFFEAD8B1),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Text(
                    _storyScriptPrompt,
                    style: const TextStyle(
                      color: Color(0xFF220815),
                      fontSize: 18.5,
                      fontWeight: FontWeight.w600,
                      height: 1.45,
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Timer Pill Container: "02:00" & "Start story ▷"
          GestureDetector(
            onTap: _toggleStoryTimer,
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: const Color(0xFFEAE0CE),
                borderRadius: BorderRadius.circular(26),
              ),
              child: Row(
                children: <Widget>[
                  const CustomPaint(
                    size: Size(20, 20),
                    painter: _ClockIconPainter(color: Color(0xFF351020)),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _formattedTimer(),
                    style: const TextStyle(
                      color: Color(0xFF220815),
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _isTimerRunning ? 'Story running' : 'Start story',
                    style: const TextStyle(
                      color: Color(0xFF7A6F62),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 10),
                  CustomPaint(
                    size: const Size(12, 14),
                    painter: _isTimerRunning
                        ? const _TimerPausePainter(color: Color(0xFF351020))
                        : const _PlayArrowPainter(color: Color(0xFF351020)),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // CTA Pill Button: "Finish story" with circular gold checkmark badge
          GestureDetector(
            onTap: _onFinishStory,
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF2E0C1B),
                borderRadius: BorderRadius.circular(30),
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
                      'Finish story',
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

          // Footer: "Skip — no pressure" & "End game"
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Flexible(
                child: GestureDetector(
                  onTap: _onSkipStory,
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

/// Custom painter for Start story play triangle icon
class _PlayArrowPainter extends CustomPainter {
  const _PlayArrowPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(2, 1)
      ..lineTo(size.width - 1, size.height * 0.5)
      ..lineTo(2, size.height - 1)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _PlayArrowPainter oldDelegate) =>
      oldDelegate.color != color;
}
