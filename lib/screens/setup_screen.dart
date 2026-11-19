import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/ads_service.dart';
import '../state/settings_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'limits_screen.dart';
import 'online_entry_screen.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  late final TextEditingController _n1;
  late final TextEditingController _n2;
  late int _a1;
  late int _a2;
  int _gameMode = 0; // 0: Saath Baithe, 1: Long Distance
  final Set<Realm> _selectedRealms = Set<Realm>.from(Realm.values);

  @override
  void initState() {
    super.initState();
    final s = context.read<SettingsController>().storage;
    _n1 = TextEditingController(text: s.name1);
    _n2 = TextEditingController(text: s.name2);
    _a1 = s.avatar1.clamp(0, kAvatars.length - 1);
    _a2 = s.avatar2.clamp(0, kAvatars.length - 1);
  }

  @override
  void dispose() {
    _n1.dispose();
    _n2.dispose();
    super.dispose();
  }

  Future<void> _onNext() async {
    final settings = context.read<SettingsController>();
    final n1 = _n1.text.trim().isEmpty ? 'Player 1' : _n1.text.trim();
    final n2 = _n2.text.trim().isEmpty ? 'Partner' : _n2.text.trim();

    await settings.storage.savePlayers(n1, n2, _a1, _a2);
    settings.tap();

    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const LimitsScreen(isSetupFlow: true),
      ),
    );
  }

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
                        'Game Setup',
                        textAlign: TextAlign.center,
                        style: AppTheme.heading(18, color: AppColors.goldSoft),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              // Scrollable Content
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  physics: const BouncingScrollPhysics(),
                  children: <Widget>[
                    // Hero Banner: "Set Your Game" + 3D Gold Die
                    _buildHeroBanner(),
                    const SizedBox(height: 20),

                    // Section: Game Mode
                    const SectionLabel('Game Mode'),
                    const SizedBox(height: 8),
                    _buildModeSelector(),
                    const SizedBox(height: 20),

                    // Section: Intensity (Auto Increase)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        const SectionLabel('Intensity (Auto Increase)'),
                        Text(
                          settings.maxLevel.label,
                          style: AppTheme.body(12, color: AppColors.gold, weight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _buildIntensityRow(settings),
                    const SizedBox(height: 20),

                    // Section: Select Realms (6)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        SectionLabel('Select Realms (${_selectedRealms.length})'),
                        Text(
                          'Tap to toggle',
                          style: AppTheme.body(11, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _buildRealmsGrid(),
                    const SizedBox(height: 20),

                    // Section: Player Profiles
                    const SectionLabel('Player Profiles'),
                    const SizedBox(height: 8),
                    _buildPlayerInput(
                      label: 'FIRST PLAYER',
                      role: 'Player 1',
                      controller: _n1,
                      avatarIndex: _a1,
                      onAvatarChanged: (idx) => setState(() => _a1 = idx),
                    ),
                    const SizedBox(height: 12),
                    _buildPlayerInput(
                      label: 'PARTNER',
                      role: 'Player 2',
                      controller: _n2,
                      avatarIndex: _a2,
                      onAvatarChanged: (idx) => setState(() => _a2 = idx),
                    ),
                    const SizedBox(height: 28),

                    // Bottom CTA
                    SizedBox(
                      width: double.infinity,
                      child: GlowButton(
                        label: 'Next →',
                        icon: Icons.arrow_forward_rounded,
                        onTap: _onNext,
                      ),
                    ),
                  ],
                ),
              ),
              const BannerAdBox(),
            ],
          ),
        ),
      ),
    );
  }

  /// Screen 4 Hero Banner: Deep card with "Set Your Game" & 3D Gold Die
  Widget _buildHeroBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF261136),
            Color(0xFF14071E),
          ],
        ),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.35),
          width: 1.2,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Set Your Game',
                  style: AppTheme.heading(18, color: Colors.white).copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Personalize your experience for a safe and exciting play.',
                  style: AppTheme.body(12, color: AppColors.textMuted).copyWith(
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          // 3D Gold Die Illustration
          _build3DGoldDie(),
        ],
      ),
    );
  }

  Widget _build3DGoldDie() {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const RadialGradient(
          center: Alignment(-0.3, -0.3),
          radius: 1.2,
          colors: <Color>[
            Color(0xFF2A1C0E),
            Color(0xFF130903),
            Color(0xFF0A0502),
          ],
        ),
        border: Border.all(color: AppColors.gold, width: 1.6),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.gold.withValues(alpha: 0.35),
            blurRadius: 14,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          // Pips
          Positioned(top: 10, left: 10, child: _pip()),
          Positioned(top: 10, right: 10, child: _pip()),
          Center(child: _pip(size: 8)),
          Positioned(bottom: 10, left: 10, child: _pip()),
          Positioned(bottom: 10, right: 10, child: _pip()),
        ],
      ),
    );
  }

  Widget _pip({double size = 6}) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.sinPlayGold,
      ),
    );
  }

  /// Screen 4: Game Mode Toggle (Saath Baithe vs Long Distance)
  Widget _buildModeSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.panelElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => setState(() => _gameMode = 0),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: _gameMode == 0 ? AppColors.goldGradient : null,
                  boxShadow: _gameMode == 0
                      ? <BoxShadow>[
                          BoxShadow(
                            color: AppColors.gold.withValues(alpha: 0.35),
                            blurRadius: 10,
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  'Saath Baithe',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _gameMode == 0 ? AppColors.goldText : AppColors.textMuted,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                context.read<SettingsController>().tap();
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const OnlineEntryScreen()),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: _gameMode == 1 ? AppColors.goldGradient : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      'Long Distance',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _gameMode == 1 ? AppColors.goldText : AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.open_in_new_rounded, size: 14, color: AppColors.textMuted),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Screen 4: 4 Intensity Cards (Sweet, Flirty, Spicy, Forbidden)
  Widget _buildIntensityRow(SettingsController settings) {
    const levels = <Level>[Level.sweet, Level.flirty, Level.spicy, Level.forbidden];

    return Row(
      children: levels.map((lvl) {
        final active = settings.maxLevel == lvl;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                settings.tap();
                settings.setMaxLevel(lvl);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: active
                      ? AppColors.gold.withValues(alpha: 0.15)
                      : AppColors.panelElevated,
                  border: Border.all(
                    color: active ? AppColors.gold : Colors.white.withValues(alpha: 0.1),
                    width: active ? 1.6 : 1,
                  ),
                  boxShadow: active
                      ? <BoxShadow>[
                          BoxShadow(
                            color: AppColors.gold.withValues(alpha: 0.25),
                            blurRadius: 10,
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  children: <Widget>[
                    Text(lvl.emoji, style: const TextStyle(fontSize: 20)),
                    const SizedBox(height: 6),
                    Text(
                      lvl.label,
                      style: AppTheme.body(
                        12,
                        color: active ? AppColors.goldSoft : AppColors.textMuted,
                        weight: active ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Icon(
                      active ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      size: 12,
                      color: active ? AppColors.gold : AppColors.textMuted.withValues(alpha: 0.5),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  /// Screen 4: 6 Realms Grid (Truth, Dare, Curse, Temptation, Wild, Mercy)
  Widget _buildRealmsGrid() {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 1.8,
      children: Realm.values.map((realm) {
        final selected = _selectedRealms.contains(realm);
        return InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            context.read<SettingsController>().tap();
            setState(() {
              if (selected && _selectedRealms.length > 1) {
                _selectedRealms.remove(realm);
              } else {
                _selectedRealms.add(realm);
              }
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: selected
                  ? AppColors.gold.withValues(alpha: 0.14)
                  : AppColors.panelElevated,
              border: Border.all(
                color: selected ? AppColors.goldSoft : Colors.white.withValues(alpha: 0.08),
                width: selected ? 1.4 : 1,
              ),
              boxShadow: selected
                  ? <BoxShadow>[
                      BoxShadow(
                        color: AppColors.gold.withValues(alpha: 0.2),
                        blurRadius: 8,
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(realm.emoji, style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    realm.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(
                      13,
                      color: selected ? Colors.white : AppColors.textMuted,
                      weight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  /// Player profile input card with avatar selector
  Widget _buildPlayerInput({
    required String label,
    required String role,
    required TextEditingController controller,
    required int avatarIndex,
    required ValueChanged<int> onAvatarChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.panelElevated,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                label,
                style: AppTheme.heading(11, color: AppColors.gold).copyWith(
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  role,
                  style: AppTheme.body(10, color: AppColors.textMuted).copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            style: AppTheme.body(15, color: Colors.white, weight: FontWeight.w600),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.panel,
              hintText: 'Enter name',
              hintStyle: AppTheme.body(14, color: AppColors.textMuted),
              prefixIcon: const Icon(Icons.person_outline_rounded, color: AppColors.gold, size: 20),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.gold, width: 1.4),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Single-row avatar scroll
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: kAvatars.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                final active = avatarIndex == idx;
                return InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    context.read<SettingsController>().tap();
                    onAvatarChanged(idx);
                  },
                  child: Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: active
                          ? AppColors.gold.withValues(alpha: 0.2)
                          : AppColors.panel,
                      border: Border.all(
                        color: active ? AppColors.gold : Colors.white.withValues(alpha: 0.08),
                        width: active ? 1.6 : 1,
                      ),
                    ),
                    child: Text(kAvatars[idx], style: const TextStyle(fontSize: 22)),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
