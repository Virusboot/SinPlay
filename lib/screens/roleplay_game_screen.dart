import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/roleplay_data.dart';
import '../state/settings_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/telegram_call_banner.dart';

class RoleplayGameScreen extends StatefulWidget {
  const RoleplayGameScreen({
    super.key,
    this.isLongDistance = false,
  });

  final bool isLongDistance;

  @override
  State<RoleplayGameScreen> createState() => _RoleplayGameScreenState();
}

class _RoleplayGameScreenState extends State<RoleplayGameScreen> {
  RoleplayStory? _selectedStory;
  bool _rolesAssigned = false;
  bool _player1IsChar1 = true; // if false, swapped

  // Act Progression
  int _currentActIndex = 0;
  Timer? _timer;
  int _secondsLeft = 90;
  bool _isTimerRunning = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startStory(RoleplayStory story) {
    setState(() {
      _selectedStory = story;
      _rolesAssigned = false;
      _currentActIndex = 0;
    });
  }

  void _confirmRoles() {
    context.read<SettingsController>().thud();
    setState(() {
      _rolesAssigned = true;
      _currentActIndex = 0;
      _secondsLeft = _selectedStory!.acts[0].durationSeconds;
    });
    _startTimer();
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

  void _nextAct() {
    if (_selectedStory == null) return;
    context.read<SettingsController>().thud();
    if (_currentActIndex < _selectedStory!.acts.length - 1) {
      setState(() {
        _currentActIndex++;
        _secondsLeft = _selectedStory!.acts[_currentActIndex].durationSeconds;
      });
      _startTimer();
    } else {
      _showStoryCompletedModal();
    }
  }

  void _showStoryCompletedModal() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.panelElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Row(
          children: <Widget>[
            const Icon(Icons.favorite_rounded, color: AppColors.crimson, size: 28),
            const SizedBox(width: 10),
            Text('Story Completed!', style: AppTheme.heading(18, color: Colors.white)),
          ],
        ),
        content: Text(
          'Aap dono ne "${_selectedStory!.title}" ka har act safalta se poora kiya! Dono ne apne characters ko behtareen tareeqe se nibhaya.',
          style: AppTheme.body(13, color: AppColors.textMuted),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _selectedStory = null;
                _rolesAssigned = false;
                _currentActIndex = 0;
              });
            },
            child: const Text('Choose Another Story', style: TextStyle(color: AppColors.gold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_selectedStory == null) {
      return _buildStoryCatalog();
    }

    if (!_rolesAssigned) {
      return _buildRoleSelection();
    }

    return _buildActGameplay();
  }

  // 1. Story Catalog
  Widget _buildStoryCatalog() {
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
                              'ROLEPLAY STORIES',
                              style: AppTheme.heading(16, color: Colors.white, weight: FontWeight.w800).copyWith(
                                letterSpacing: 1.5,
                              ),
                            ),
                            Text(
                              'Select a romantic / sensual fantasy',
                              style: AppTheme.body(11, color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (widget.isLongDistance) const TelegramCallBanner(compact: true),
                  ],
                ),
              ),

              // Stories List
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                  physics: const BouncingScrollPhysics(),
                  itemCount: kRoleplayStories.length,
                  itemBuilder: (context, index) {
                    final story = kRoleplayStories[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 18),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: AppColors.gold.withValues(alpha: 0.5),
                            width: 1.4,
                          ),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.55),
                              blurRadius: 20,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Stack(
                            children: <Widget>[
                              // Background Luxury Artwork
                              Positioned.fill(
                                child: Image.asset(
                                  'assets/images/category_roleplay.png',
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const SizedBox(),
                                ),
                              ),
                              // Cinematic Vignette Overlay
                              Positioned.fill(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      stops: const <double>[0.0, 0.4, 0.85, 1.0],
                                      colors: <Color>[
                                        Colors.black.withValues(alpha: 0.4),
                                        const Color(0xFF1B0728).withValues(alpha: 0.85),
                                        const Color(0xFF0F0418).withValues(alpha: 0.96),
                                        AppColors.night,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              // Interactive Content
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(24),
                                  onTap: () => _startStory(story),
                                  child: Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: <Widget>[
                                            Container(
                                              padding: const EdgeInsets.all(10),
                                              decoration: BoxDecoration(
                                                color: Colors.black.withValues(alpha: 0.65),
                                                borderRadius: BorderRadius.circular(16),
                                                border: Border.all(color: AppColors.goldSoft.withValues(alpha: 0.5)),
                                              ),
                                              child: Icon(story.icon, color: AppColors.gold, size: 24),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: AppColors.crimson.withValues(alpha: 0.25),
                                                borderRadius: BorderRadius.circular(12),
                                                border: Border.all(color: AppColors.crimsonBright, width: 1),
                                              ),
                                              child: Text(
                                                story.badge,
                                                style: const TextStyle(
                                                  color: AppColors.crimsonBright,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w800,
                                                  letterSpacing: 0.8,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 14),
                                        Text(
                                          story.title,
                                          style: AppTheme.displayHeading(20, color: Colors.white, weight: FontWeight.w800),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          story.tagline,
                                          style: AppTheme.body(12, color: AppColors.goldSoft, weight: FontWeight.w600),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          story.synopsis,
                                          style: AppTheme.body(12, color: AppColors.textMuted, height: 1.4),
                                        ),
                                        const SizedBox(height: 14),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: Colors.black.withValues(alpha: 0.4),
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(color: Colors.white10),
                                          ),
                                          child: Row(
                                            children: <Widget>[
                                              Text(story.char1.avatar, style: const TextStyle(fontSize: 16)),
                                              const SizedBox(width: 4),
                                              Expanded(
                                                child: Text(
                                                  story.char1.name,
                                                  style: const TextStyle(fontSize: 11, color: Colors.white70, fontWeight: FontWeight.w600),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              const Text(' vs ', style: TextStyle(fontSize: 11, color: AppColors.gold, fontWeight: FontWeight.bold)),
                                              Text(story.char2.avatar, style: const TextStyle(fontSize: 16)),
                                              const SizedBox(width: 4),
                                              Expanded(
                                                child: Text(
                                                  story.char2.name,
                                                  style: const TextStyle(fontSize: 11, color: Colors.white70, fontWeight: FontWeight.w600),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.end,
                                          children: <Widget>[
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                              decoration: BoxDecoration(
                                                color: AppColors.gold.withValues(alpha: 0.15),
                                                borderRadius: BorderRadius.circular(14),
                                                border: Border.all(color: AppColors.gold.withValues(alpha: 0.45)),
                                              ),
                                              child: const Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: <Widget>[
                                                  Text(
                                                    'Play Story Script',
                                                    style: TextStyle(
                                                      color: AppColors.gold,
                                                      fontSize: 11,
                                                      fontWeight: FontWeight.w700,
                                                    ),
                                                  ),
                                                  SizedBox(width: 6),
                                                  Icon(Icons.arrow_forward_rounded, color: AppColors.gold, size: 14),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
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
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 2. Role Selection View
  Widget _buildRoleSelection() {
    final story = _selectedStory!;
    final charA = _player1IsChar1 ? story.char1 : story.char2;
    final charB = _player1IsChar1 ? story.char2 : story.char1;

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
                  children: <Widget>[
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.goldSoft, size: 20),
                      onPressed: () => setState(() => _selectedStory = null),
                    ),
                    const SizedBox(width: 4),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'ASSIGN ROLES',
                          style: AppTheme.heading(16, color: Colors.white, weight: FontWeight.w800).copyWith(
                            letterSpacing: 1.5,
                          ),
                        ),
                        Text(
                          story.title,
                          style: AppTheme.body(11, color: AppColors.goldSoft),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: <Widget>[
                      // Swap Button
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () {
                            setState(() => _player1IsChar1 = !_player1IsChar1);
                            context.read<SettingsController>().tap();
                          },
                          icon: const Icon(Icons.swap_horiz_rounded, color: AppColors.gold),
                          label: const Text('Swap Roles', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold)),
                        ),
                      ),

                      // Player 1 Card
                      _buildRoleCard(
                        playerLabel: 'PLAYER 1',
                        character: charA,
                        isPrimary: true,
                      ),

                      const SizedBox(height: 16),

                      // Player 2 Card
                      _buildRoleCard(
                        playerLabel: 'PLAYER 2',
                        character: charB,
                        isPrimary: false,
                      ),

                      const SizedBox(height: 24),

                      // Start Story Action
                      GlowButton(
                        label: 'ENTER ACT 1: THE SPARK',
                        icon: Icons.play_arrow_rounded,
                        onTap: _confirmRoles,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleCard({
    required String playerLabel,
    required RoleplayCharacter character,
    required bool isPrimary,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.panelElevated,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isPrimary ? AppColors.gold : AppColors.crimson.withValues(alpha: 0.6),
          width: 1.4,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (isPrimary ? AppColors.gold : AppColors.crimson).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  playerLabel,
                  style: TextStyle(
                    color: isPrimary ? AppColors.goldSoft : AppColors.crimsonBright,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(character.avatar, style: const TextStyle(fontSize: 28)),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            character.name,
            style: AppTheme.heading(18, color: Colors.white, weight: FontWeight.w800),
          ),
          Text(
            character.title,
            style: AppTheme.body(12, color: AppColors.goldSoft, weight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            character.description,
            style: AppTheme.body(12, color: AppColors.textMuted),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '💡 Mindset: ${character.mindset}',
                  style: const TextStyle(fontSize: 11, color: Colors.white70),
                ),
                const SizedBox(height: 4),
                Text(
                  '👗 Style: ${character.dressTip}',
                  style: const TextStyle(fontSize: 11, color: AppColors.goldSoft),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 3. Act Gameplay View
  Widget _buildActGameplay() {
    final story = _selectedStory!;
    final act = story.acts[_currentActIndex];
    final charA = _player1IsChar1 ? story.char1 : story.char2;
    final charB = _player1IsChar1 ? story.char2 : story.char1;

    final line1 = _player1IsChar1 ? act.char1Line : act.char2Line;
    final line2 = _player1IsChar1 ? act.char2Line : act.char1Line;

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
                          onPressed: () => setState(() => _rolesAssigned = false),
                        ),
                        const SizedBox(width: 4),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              act.title.toUpperCase(),
                              style: AppTheme.heading(15, color: Colors.white, weight: FontWeight.w800).copyWith(
                                letterSpacing: 1.2,
                              ),
                            ),
                            Text(
                              'Act ${_currentActIndex + 1} of ${story.acts.length} • ${story.title}',
                              style: AppTheme.body(11, color: AppColors.goldSoft),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (widget.isLongDistance) const TelegramCallBanner(compact: true),
                  ],
                ),
              ),

              // Content Body
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: <Widget>[
                      // Atmosphere Narrative Banner
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.panelElevated,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const Icon(Icons.theater_comedy_rounded, color: AppColors.gold, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                act.atmosphere,
                                style: AppTheme.body(12, color: AppColors.goldSoft, height: 1.4),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Player 1 Dialogue
                      _buildDialogueCard(
                        player: 'Player 1 (${charA.name})',
                        avatar: charA.avatar,
                        dialogue: line1,
                        isPrimary: true,
                      ),

                      const SizedBox(height: 14),

                      // Player 2 Dialogue
                      _buildDialogueCard(
                        player: 'Player 2 (${charB.name})',
                        avatar: charB.avatar,
                        dialogue: line2,
                        isPrimary: false,
                      ),

                      const SizedBox(height: 16),

                      // Physical Action Command Box
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: <Color>[Color(0xFF38102C), Color(0xFF1E0722)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.crimson, width: 1.4),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: AppColors.crimson.withValues(alpha: 0.2),
                              blurRadius: 18,
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                const Icon(Icons.local_fire_department_rounded, color: AppColors.crimsonBright, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  'PHYSICAL ACTION COMMAND:',
                                  style: AppTheme.heading(12, color: AppColors.crimsonBright, weight: FontWeight.w800),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              act.actionCommand,
                              style: AppTheme.body(14, color: Colors.white, height: 1.45, weight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Timer
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: AppColors.panelElevated,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                const Icon(Icons.timer_rounded, color: AppColors.gold, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  'Act Timer: ${_secondsLeft ~/ 60}:${(_secondsLeft % 60).toString().padLeft(2, '0')}',
                                  style: AppTheme.heading(15, color: Colors.white),
                                ),
                              ],
                            ),
                            IconButton(
                              icon: Icon(
                                _isTimerRunning ? Icons.pause_circle_rounded : Icons.play_circle_rounded,
                                color: AppColors.gold,
                              ),
                              onPressed: () {
                                if (_isTimerRunning) {
                                  _timer?.cancel();
                                  setState(() => _isTimerRunning = false);
                                } else {
                                  _startTimer();
                                }
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Next Act Button
                      GlowButton(
                        label: _currentActIndex < story.acts.length - 1
                            ? 'NEXT ACT (${_currentActIndex + 2}/${story.acts.length})'
                            : 'CLIMAX COMPLETE • FINISH STORY',
                        icon: Icons.arrow_forward_rounded,
                        onTap: _nextAct,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDialogueCard({
    required String player,
    required String avatar,
    required String dialogue,
    required bool isPrimary,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.panelElevated,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: (isPrimary ? AppColors.gold : AppColors.crimson).withValues(alpha: 0.5),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(avatar, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text(
                player,
                style: TextStyle(
                  color: isPrimary ? AppColors.goldSoft : AppColors.crimsonBright,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              const Text(
                'Say out loud 💬',
                style: TextStyle(fontSize: 10, color: AppColors.textDim),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            dialogue,
            style: AppTheme.body(14, color: Colors.white, height: 1.45, weight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

