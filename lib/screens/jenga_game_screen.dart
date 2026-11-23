import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/jenga_positions_data.dart';
import '../state/settings_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/telegram_call_banner.dart';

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
  final Set<int> _pulledNumbers = <int>{};
  int _score = 0;
  bool _isRolling = false;
  late final AnimationController _rollAnimController;

  // Active Challenge Timer
  Timer? _timer;
  int _secondsLeft = 0;
  bool _isTimerRunning = false;

  @override
  void initState() {
    super.initState();
    _rollAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _rollAnimController.dispose();
    super.dispose();
  }

  void _pullRandomBlock() {
    if (_pulledNumbers.length >= 100) {
      _showAllCompletedDialog();
      return;
    }

    final settings = context.read<SettingsController>();
    settings.thud();

    setState(() {
      _isRolling = true;
    });
    _rollAnimController.forward(from: 0.0);

    // Pick a random unpulled number between 1 and 100
    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      final available = List<int>.generate(100, (i) => i + 1)
          .where((n) => !_pulledNumbers.contains(n))
          .toList();

      final randomNum = available[Random().nextInt(available.length)];
      final pos = kJengaPositions.firstWhere(
        (p) => p.number == randomNum,
        orElse: () => kJengaPositions[(randomNum - 1) % kJengaPositions.length],
      );

      setState(() {
        _isRolling = false;
        _pulledNumbers.add(randomNum);
        _secondsLeft = pos.timerSeconds;
        _isTimerRunning = false;
      });

      _startTimer();
      _showPositionModal(pos);
    });
  }

  void _pullSpecificBlock(int blockNumber) {
    if (_pulledNumbers.contains(blockNumber)) return;
    final pos = kJengaPositions.firstWhere(
      (p) => p.number == blockNumber,
      orElse: () => kJengaPositions[(blockNumber - 1) % kJengaPositions.length],
    );

    setState(() {
      _pulledNumbers.add(blockNumber);
      _secondsLeft = pos.timerSeconds;
      _isTimerRunning = false;
    });

    _startTimer();
    _showPositionModal(pos);
  }

  void _startTimer() {
    _timer?.cancel();
    _isTimerRunning = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_secondsLeft > 0) {
        setState(() => _secondsLeft--);
      } else {
        t.cancel();
        setState(() => _isTimerRunning = false);
        context.read<SettingsController>().thud();
      }
    });
  }

  void _toggleTimer() {
    if (_isTimerRunning) {
      _timer?.cancel();
      setState(() => _isTimerRunning = false);
    } else {
      _startTimer();
    }
  }

  void _showAllCompletedDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.panelElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: <Widget>[
            const Icon(Icons.emoji_events_rounded, color: AppColors.gold, size: 28),
            const SizedBox(width: 10),
            Text('Tower Complete!', style: AppTheme.heading(18, color: Colors.white)),
          ],
        ),
        content: Text(
          'Aapne saare 100 Jenga intimacy blocks explore kar liye hain! Total score: $_score points.',
          style: AppTheme.body(13, color: AppColors.textMuted),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _pulledNumbers.clear();
                _score = 0;
              });
            },
            child: const Text('Reset Tower', style: TextStyle(color: AppColors.gold)),
          ),
        ],
      ),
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
              height: MediaQuery.of(context).size.height * 0.88,
              decoration: const BoxDecoration(
                color: AppColors.nightSoft,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                border: Border(
                  top: BorderSide(color: AppColors.gold, width: 2),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: Column(
                children: <Widget>[
                  // Drag handle
                  Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Top Header: Number & Category Badge
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.panelElevated,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.hairline),
                        ),
                        child: Text(
                          'Block #${pos.number}',
                          style: const TextStyle(
                            color: AppColors.gold,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.panelElevated,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.hairline),
                        ),
                        child: Text(
                          'Level ${pos.intensity} • ${pos.category}',
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Graphic Sticker / Position Emblem Card
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        children: <Widget>[
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.hairline, width: 1.0),
                              boxShadow: const <BoxShadow>[
                                BoxShadow(
                                  color: Colors.black38,
                                  blurRadius: 16,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Stack(
                                children: <Widget>[
                                  // Background Art
                                  Positioned.fill(
                                    child: Image.asset(
                                      'assets/images/category_jenga.png',
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => const SizedBox(),
                                    ),
                                  ),
                                  // Ambient Dark Vignette
                                  Positioned.fill(
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: <Color>[
                                            const Color(0xFF15101C).withValues(alpha: 0.85),
                                            const Color(0xFF0F0D15).withValues(alpha: 0.94),
                                            AppColors.night,
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Card Details
                                  Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      children: <Widget>[
                                        // Sticker Icon Box
                                        Container(
                                          width: 64,
                                          height: 64,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: AppColors.panelElevated,
                                            border: Border.all(color: AppColors.hairline),
                                          ),
                                          child: Icon(
                                            pos.icon,
                                            color: AppColors.gold,
                                            size: 32,
                                          ),
                                        ),
                                        const SizedBox(height: 14),

                                        // Title
                                        Text(
                                          pos.title,
                                          style: AppTheme.displayHeading(22, color: AppColors.textPrimary, weight: FontWeight.w600),
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          pos.hindiTitle,
                                          style: AppTheme.body(13, color: AppColors.textMuted, weight: FontWeight.w500),
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: 16),

                                        // Instruction Box
                                        Container(
                                          padding: const EdgeInsets.all(14),
                                          decoration: BoxDecoration(
                                            color: const Color(0x33000000),
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(color: AppColors.hairline),
                                          ),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: <Widget>[
                                              Row(
                                                children: <Widget>[
                                                  const Icon(Icons.touch_app_rounded, color: AppColors.gold, size: 15),
                                                  const SizedBox(width: 6),
                                                  Text(
                                                    'How to do this challenge',
                                                    style: AppTheme.heading(12, color: AppColors.textMuted, weight: FontWeight.w600),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                pos.instruction,
                                                style: AppTheme.body(13, color: AppColors.textPrimary, height: 1.5),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Timer & Controls
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColors.panelElevated,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: Colors.white12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Row(
                                  children: <Widget>[
                                    Icon(
                                      Icons.timer_rounded,
                                      color: _secondsLeft <= 10 ? AppColors.crimson : AppColors.gold,
                                      size: 24,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${_secondsLeft ~/ 60}:${(_secondsLeft % 60).toString().padLeft(2, '0')}',
                                      style: AppTheme.heading(
                                        20,
                                        color: _secondsLeft <= 10 ? AppColors.crimson : Colors.white,
                                        weight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  children: <Widget>[
                                    IconButton(
                                      icon: Icon(
                                        _isTimerRunning ? Icons.pause_circle_rounded : Icons.play_circle_rounded,
                                        color: AppColors.gold,
                                        size: 32,
                                      ),
                                      onPressed: () {
                                        _toggleTimer();
                                        setModalState(() {});
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.replay_rounded, color: AppColors.textMuted, size: 22),
                                      onPressed: () {
                                        setState(() => _secondsLeft = pos.timerSeconds);
                                        setModalState(() {});
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          if (widget.isLongDistance) ...<Widget>[
                            const SizedBox(height: 14),
                            const TelegramCallBanner(compact: true),
                          ],
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Action Buttons
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: GlowButton(
                          label: 'Pass / Penalty',
                          secondary: true,
                          onTap: () {
                            Navigator.pop(modalCtx);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GlowButton(
                          label: 'Done (+10 Pts)',
                          icon: Icons.check_circle_rounded,
                          onTap: () {
                            setState(() => _score += 10);
                            context.read<SettingsController>().thud();
                            Navigator.pop(modalCtx);
                          },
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
    final progress = _pulledNumbers.length / 100.0;

    return Scaffold(
      backgroundColor: AppColors.night,
      body: NightBackground(
        child: SafeArea(
          child: Column(
            children: <Widget>[
              // Top Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.goldSoft, size: 20),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 4),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'JENGA 1 TO 100',
                              style: AppTheme.heading(16, color: Colors.white, weight: FontWeight.w800).copyWith(
                                letterSpacing: 1.5,
                              ),
                            ),
                            Text(
                              'Intimacy Tower & Positions',
                              style: AppTheme.body(11, color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Row(
                      children: <Widget>[
                        // Score Badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.panelElevated,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
                          ),
                          child: Row(
                            children: <Widget>[
                              const Icon(Icons.star_rounded, color: AppColors.gold, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                '$_score PTS',
                                style: AppTheme.heading(11, color: AppColors.goldSoft),
                              ),
                            ],
                          ),
                        ),
                        if (widget.isLongDistance) ...<Widget>[
                          const SizedBox(width: 8),
                          const TelegramCallBanner(compact: true),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              // Progress Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Column(
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          '${_pulledNumbers.length}/100 Blocks Drawn',
                          style: AppTheme.body(11, color: AppColors.goldSoft, weight: FontWeight.w600),
                        ),
                        Text(
                          '${100 - _pulledNumbers.length} Remaining',
                          style: AppTheme.body(11, color: AppColors.textDim),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        backgroundColor: Colors.white12,
                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.gold),
                      ),
                    ),
                  ],
                ),
              ),

              // Main Auto-Pull Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: GlowButton(
                  label: _isRolling ? 'DRAWING BLOCK...' : '🎲 AUTOMATIC PULL BLOCK (1-100)',
                  icon: Icons.casino_rounded,
                  onTap: _isRolling ? null : _pullRandomBlock,
                ),
              ),

              // 100-Block Interactive Tower Grid
              Expanded(
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.panel.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: GridView.builder(
                    physics: const BouncingScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 5,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 1.4,
                    ),
                    itemCount: 100,
                    itemBuilder: (context, index) {
                      final num = index + 1;
                      final isPulled = _pulledNumbers.contains(num);

                      return InkWell(
                        onTap: () => _pullSpecificBlock(num),
                        borderRadius: BorderRadius.circular(10),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: isPulled
                                ? AppColors.panelElevated.withValues(alpha: 0.3)
                                : (num % 10 == 0
                                    ? AppColors.gold.withValues(alpha: 0.25)
                                    : AppColors.panelElevated),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isPulled
                                  ? Colors.white10
                                  : (num % 10 == 0 ? AppColors.gold : Colors.white24),
                              width: isPulled ? 0.8 : 1.2,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '$num',
                            style: TextStyle(
                              color: isPulled
                                  ? AppColors.textDim
                                  : (num % 10 == 0 ? AppColors.goldBright : Colors.white),
                              fontSize: 13,
                              fontWeight: isPulled ? FontWeight.normal : FontWeight.bold,
                              decoration: isPulled ? TextDecoration.lineThrough : null,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
