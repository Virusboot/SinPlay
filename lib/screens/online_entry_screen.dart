import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../models/models.dart';
import '../state/online_controller.dart';
import '../state/settings_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/server_dialog.dart';
import 'lobby_screen.dart';

class OnlineEntryScreen extends StatefulWidget {
  const OnlineEntryScreen({super.key});

  @override
  State<OnlineEntryScreen> createState() => _OnlineEntryScreenState();
}

class _OnlineEntryScreenState extends State<OnlineEntryScreen> {
  late final TextEditingController _name;
  final TextEditingController _code = TextEditingController();
  late int _avatar;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final s = context.read<SettingsController>().storage;
    _name = TextEditingController(text: s.name1.isEmpty ? 'Player 1' : s.name1);
    _avatar = s.avatar1.clamp(0, kAvatars.length - 1);
  }

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _go({required bool create}) async {
    final settings = context.read<SettingsController>();
    final online = context.read<OnlineGameController>();
    final nav = Navigator.of(context);

    if (isPlaceholderServer(settings.serverUrl)) {
      await showServerDialog(context);
      if (!mounted || isPlaceholderServer(settings.serverUrl)) return;
    }
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Please enter your name.');
      return;
    }
    if (!create && _code.text.trim().length < 4) {
      setState(() => _error = 'Please enter a valid room code.');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    final s = settings.storage;
    await s.savePlayers(name, s.name2, _avatar, s.avatar2);

    final err = create
        ? await online.create(name, _avatar)
        : await online.join(_code.text, name, _avatar);
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _busy = false;
        _error = err;
      });
      return;
    }
    settings.thud();
    nav.pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const LobbyScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final noServer = isPlaceholderServer(settings.serverUrl);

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
                        'Long Distance',
                        textAlign: TextAlign.center,
                        style: AppTheme.heading(18, color: AppColors.goldSoft),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.settings_outlined, color: AppColors.textMuted, size: 20),
                      onPressed: () => showServerDialog(context),
                      tooltip: 'Server Settings',
                    ),
                  ],
                ),
              ),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(22, 10, 22, 24),
                  physics: const BouncingScrollPhysics(),
                  children: <Widget>[
                    // Screen 6 Hero: Connected Phones Graphic
                    _buildConnectedHero(),
                    const SizedBox(height: 22),

                    // Header & Subtitle
                    Text(
                      'Connect with Your Partner',
                      textAlign: TextAlign.center,
                      style: AppTheme.heading(22, color: Colors.white).copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Create a room and share the code, or enter your partner\'s code to join.',
                      textAlign: TextAlign.center,
                      style: AppTheme.body(13, color: AppColors.textMuted).copyWith(height: 1.4),
                    ),
                    const SizedBox(height: 20),

                    if (noServer)
                      Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.crimson.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.crimsonBright.withValues(alpha: 0.5)),
                        ),
                        child: Row(
                          children: <Widget>[
                            const Icon(Icons.dns_outlined, color: AppColors.crimsonBright, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Tap top right gear to configure relay server address.',
                                style: AppTheme.body(12, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),

                    if (_error != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.crimson.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.crimsonBright),
                        ),
                        child: Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: AppTheme.body(12, color: Colors.white),
                        ),
                      ),

                    // Code Input Box (Screen 6: [ 7 ] [ 4 ] [ 2 ] [ 9 ])
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.panelElevated,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.gold.withValues(alpha: 0.4), width: 1.2),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: AppColors.gold.withValues(alpha: 0.15),
                            blurRadius: 14,
                          ),
                        ],
                      ),
                      child: Row(
                        children: <Widget>[
                          const Icon(Icons.key_rounded, color: AppColors.gold, size: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _code,
                              textAlign: TextAlign.center,
                              style: AppTheme.heading(22, color: AppColors.goldSoft).copyWith(
                                letterSpacing: 8,
                                fontWeight: FontWeight.w800,
                              ),
                              textCapitalization: TextCapitalization.characters,
                              decoration: InputDecoration(
                                hintText: 'ENTER CODE',
                                hintStyle: AppTheme.heading(14, color: AppColors.textMuted).copyWith(
                                  letterSpacing: 2,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.content_paste_rounded, color: AppColors.goldSoft, size: 20),
                            onPressed: () async {
                              final data = await Clipboard.getData('text/plain');
                              if (data?.text != null) {
                                setState(() => _code.text = data!.text!.trim());
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Primary Button: Share / Create Room Code
                    SizedBox(
                      width: double.infinity,
                      child: GlowButton(
                        label: _busy ? 'Creating...' : 'Share Room Code',
                        icon: Icons.send_rounded,
                        onTap: _busy ? null : () => _go(create: true),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Secondary Button: Join with Code
                    SizedBox(
                      width: double.infinity,
                      child: GlowButton(
                        label: 'Join with Code',
                        icon: Icons.login_rounded,
                        secondary: true,
                        onTap: _busy ? null : () => _go(create: false),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Telegram Call Integration Banner (Screen 6 Bottom Card)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF131D2E),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFF2AABEE).withValues(alpha: 0.4),
                          width: 1.2,
                        ),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: const Color(0xFF2AABEE).withValues(alpha: 0.15),
                            blurRadius: 16,
                          ),
                        ],
                      ),
                      child: Row(
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFF2AABEE),
                            ),
                            child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'Video Call on Telegram',
                                  style: AppTheme.heading(14, color: Colors.white).copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Start a Telegram video call with your partner after joining the room.',
                                  style: AppTheme.body(12, color: AppColors.textMuted).copyWith(
                                    height: 1.35,
                                  ),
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
            ],
          ),
        ),
      ),
    );
  }

  /// Screen 6 Connected Duo Phone Mockup Graphic
  Widget _buildConnectedHero() {
    final s = context.read<SettingsController>().storage;
    final a1 = _avatar.clamp(0, kAvatars.length - 1);
    final a2 = s.avatar2.clamp(0, kAvatars.length - 1);

    return Center(
      child: SizedBox(
        width: 260,
        height: 140,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            // Connecting Glow Beam
            Container(
              height: 2,
              width: 160,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[
                    Color(0xFF2AABEE),
                    AppColors.gold,
                    Color(0xFF2AABEE),
                  ],
                ),
              ),
            ),

            // Telegram Plane Center Badge
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF2AABEE),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFF2AABEE).withValues(alpha: 0.5),
                    blurRadius: 16,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
            ),

            // Left Phone Frame (Player 1)
            Positioned(
              left: 10,
              child: _phoneMockup(kAvatars[a1]),
            ),

            // Right Phone Frame (Partner)
            Positioned(
              right: 10,
              child: _phoneMockup(kAvatars[a2]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _phoneMockup(String avatar) {
    return Container(
      width: 74,
      height: 124,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFF281136),
            Color(0xFF12061A),
          ],
        ),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.5),
          width: 1.5,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.6),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.panelElevated,
            border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
          ),
          child: Center(
            child: Text(avatar, style: const TextStyle(fontSize: 24)),
          ),
        ),
      ),
    );
  }
}
