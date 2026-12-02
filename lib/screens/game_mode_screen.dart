import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../state/settings_controller.dart';
import '../widgets/luxury_motion.dart';
import 'game_category_screen.dart';
import 'settings_screen.dart';

enum AppGameMode {
  together,
  longDistance,
  unknown,
}

/// Screen 4: Game Mode Select (Figma Exact Match)
/// - Background: #F7EEDC (Cream)
/// - Top wave section: Dark wine gradient (#381022 to #220815)
/// - 3D Padlock heart graphic overlapping the wave
/// - Card 1 (Dark Wine): Saath Baithe / Together (hearts sticker)
/// - Card 2 (Sky Blue): Long Distance (paper plane sticker)
/// - Card 3 (Blush Pink): Unknown Player (masquerade masks sticker)
/// - Pill button: "Continue" with diagonal arrow
class GameModeSelectScreen extends StatefulWidget {
  const GameModeSelectScreen({super.key});

  @override
  State<GameModeSelectScreen> createState() => _GameModeSelectScreenState();
}

class _GameModeSelectScreenState extends State<GameModeSelectScreen> {
  AppGameMode _selectedMode = AppGameMode.together;

  void _selectAndOpen(BuildContext context, AppGameMode mode) {
    setState(() => _selectedMode = mode);
    _onContinue(context);
  }

  void _onContinue(BuildContext context) {
    final settings = context.read<SettingsController>();
    settings.tap();

    if (_selectedMode == AppGameMode.unknown) {
      _showUnknownComingSoonDialog(context);
      return;
    }

    Navigator.push(
      context,
      luxuryRoute(GameCategoryScreen(gameMode: _selectedMode)),
    );
  }

  void _openSettings(BuildContext context) {
    context.read<SettingsController>().tap();
    Navigator.push(
      context,
      luxuryRoute(const SettingsScreen()),
    );
  }

  void _showEditNamesSheet(BuildContext context) {
    final settings = context.read<SettingsController>();
    settings.tap();
    final c1 = TextEditingController(text: settings.player1Name);
    final c2 = TextEditingController(text: settings.player2Name);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Color(0xFFF7EEDC),
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              border: Border(
                top: BorderSide(color: Color(0xFF2E0C1B), width: 1.5),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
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
                const SizedBox(height: 18),
                Text(
                  'Couple Names',
                  style: GoogleFonts.manrope(
                    color: const Color(0xFF220815),
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  'Personalize every card and turn for the two of you.',
                  style: GoogleFonts.manrope(
                    color: const Color(0xFF7A6F62),
                    fontSize: 13,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: c1,
                  style: GoogleFonts.manrope(
                    color: const Color(0xFF220815),
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Player 1',
                    labelStyle: GoogleFonts.manrope(
                      color: const Color(0xFF6B3547),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFFDCC8B9)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: c2,
                  style: GoogleFonts.manrope(
                    color: const Color(0xFF220815),
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Player 2',
                    labelStyle: GoogleFonts.manrope(
                      color: const Color(0xFF6B3547),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFFDCC8B9)),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                TactileTap(
                  onTap: () async {
                    await settings.setPlayerNames(c1.text, c2.text);
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2E0C1B),
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: Center(
                      child: Text(
                        'Save Names',
                        style: GoogleFonts.manrope(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showUnknownComingSoonDialog(BuildContext context) {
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
              Image.asset(
                'assets/images/mode_masks.png',
                width: 80,
                height: 80,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 14),
              const Text(
                'Unknown Player Matchmaking',
                style: TextStyle(
                  color: Color(0xFF220815),
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Meet someone unexpected with live verification and safe anonymous play. Dropping in Edition 2.0!',
                style: TextStyle(
                  color: Color(0xFF7A6F62),
                  fontSize: 13,
                  height: 1.45,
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
                      'Got it',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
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

  @override
  Widget build(BuildContext context) {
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
                    // Top Curved Wave Background
                    Stack(
                      clipBehavior: Clip.none,
                      children: <Widget>[
                        ClipPath(
                          clipper: const _HeaderWaveClipper(),
                          child: Container(
                            width: double.infinity,
                            constraints: const BoxConstraints(minHeight: 286),
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: <Color>[
                                  Color(0xFF381022),
                                  Color(0xFF220815),
                                ],
                              ),
                            ),
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 26, 24, 40),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            // Top Bar: "A LITTLE PLAY. A LOT OF SPARK." & "18+" badge
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    'A LITTLE PLAY. A LOT OF SPARK.',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.manrope(
                                      color: const Color(0xFFD4AF7A),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () => _openSettings(context),
                                  behavior: HitTestBehavior.opaque,
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white.withValues(alpha: 0.25),
                                        width: 1.0,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.settings_outlined,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.25),
                                      width: 1.0,
                                    ),
                                  ),
                                  child: Text(
                                    '18+',
                                    style: GoogleFonts.manrope(
                                      color: Colors.white,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 20),

                            // Headline: "Choose your vibe.\nPlay your way."
                            RichText(
                              text: TextSpan(
                                children: <TextSpan>[
                                  TextSpan(
                                    text: 'Choose your vibe.\n',
                                    style: GoogleFonts.manrope(
                                      color: Colors.white,
                                      fontSize: 34,
                                      fontWeight: FontWeight.w800,
                                      height: 1.15,
                                      letterSpacing: -0.6,
                                    ),
                                  ),
                                  TextSpan(
                                    text: 'Play your way.',
                                    style: GoogleFonts.bodoniModa(
                                      color: const Color(0xFFE8D3A7),
                                      fontSize: 34,
                                      fontStyle: FontStyle.italic,
                                      fontWeight: FontWeight.w400,
                                      height: 1.15,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 12),

                            // Subtitle (with right margin so sticker never overlaps)
                            Padding(
                              padding: const EdgeInsets.only(right: 108),
                              child: Text(
                                'Pick how you and your partner\nwant to connect tonight.',
                                style: GoogleFonts.manrope(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  fontSize: 13.5,
                                  height: 1.45,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // 3D Padlock Sticker sitting over the curve on the right (Figma Image 9)
                Positioned(
                  bottom: -14,
                  right: 16,
                  child: FloatingSticker(
                    amplitude: 3.5,
                    child: Image.asset(
                      'assets/images/padlock_sticker.png',
                      width: 122,
                      height: 122,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                    ),
                  ),
                ),
              ],
            ),

            // Scrollable Mode Cards (Cream Section)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    // Card 1: Saath Baithe (Together)
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 50),
                      child: _buildTogetherCard(
                        isSelected: _selectedMode == AppGameMode.together,
                        onTap: () => _selectAndOpen(context, AppGameMode.together),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Card 2: Long Distance
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 120),
                      child: _buildLongDistanceCard(
                        isSelected: _selectedMode == AppGameMode.longDistance,
                        onTap: () => _selectAndOpen(context, AppGameMode.longDistance),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Card 3: Unknown Player (Coming Soon)
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 190),
                      child: _buildUnknownCard(
                        isSelected: _selectedMode == AppGameMode.unknown,
                        onTap: () => _selectAndOpen(context, AppGameMode.unknown),
                      ),
                    ),

                    const Spacer(),

                    // Couple Names Pill
                    Builder(
                      builder: (ctx) {
                        final settings = ctx.watch<SettingsController>();
                        return Center(
                          child: GestureDetector(
                            onTap: () => _showEditNamesSheet(ctx),
                            behavior: HitTestBehavior.opaque,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2E0C1B).withValues(alpha: 0.07),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: const Color(0xFF2E0C1B).withValues(alpha: 0.16),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.favorite_rounded,
                                    size: 13,
                                    color: Color(0xFF6B3547),
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      '${settings.player1Name} & ${settings.player2Name}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.manrope(
                                        color: const Color(0xFF2E0C1B),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '• Edit',
                                    style: GoogleFonts.manrope(
                                      color: const Color(0xFF6B3547),
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 10),

                    // Footer Notice
                    Center(
                      child: Text(
                        'Choose your people. Make your own rules.',
                        style: GoogleFonts.manrope(
                          color: const Color(0xFF8A7E72),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    SizedBox(height: max(24.0, MediaQuery.of(context).padding.bottom + 12)),
                  ],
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

  Widget _buildTogetherCard({
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return TactileTap(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 134),
        padding: const EdgeInsets.fromLTRB(22, 20, 18, 20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[Color(0xFF391123), Color(0xFF230916)],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? const Color(0xFFE8D3A7) : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.16),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        'SAATH BAITHE',
                        style: GoogleFonts.manrope(
                          color: const Color(0xFFE8D3A7),
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.6,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Same room.\nShared energy.',
                        style: GoogleFonts.manrope(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        '2 players • One device',
                        style: GoogleFonts.manrope(
                          color: const Color(0xFFD4AF7A),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Image.asset(
                  'assets/images/mode_hearts.png',
                  width: 96,
                  height: 84,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                ),
              ],
            ),

            Positioned(
              top: 0,
              right: 0,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAD8B1).withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 11,
                  color: Color(0xFF351020),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLongDistanceCard({
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return TactileTap(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 134),
        padding: const EdgeInsets.fromLTRB(22, 20, 18, 20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[Color(0xFF281F3D), Color(0xFF171126)],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? const Color(0xFFD4AF7A) : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.16),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        'LONG DISTANCE',
                        style: GoogleFonts.manrope(
                          color: const Color(0xFFB9A8E3),
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.6,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Miles apart.\nStill connected.',
                        style: GoogleFonts.manrope(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        '2 players • Video call',
                        style: GoogleFonts.manrope(
                          color: const Color(0xFFD6CBEF),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Image.asset(
                  'assets/images/mode_plane.png',
                  width: 92,
                  height: 84,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                ),
              ],
            ),

            Positioned(
              top: 0,
              right: 0,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: const Color(0xFFB9A8E3).withValues(alpha: 0.25),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 11,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnknownCard({
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return TactileTap(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 130),
        padding: const EdgeInsets.fromLTRB(22, 20, 18, 20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[Color(0xFFF6DCE3), Color(0xFFEAC8D2)],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? const Color(0xFF2E0C1B) : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        'COMING SOON',
                        style: GoogleFonts.manrope(
                          color: const Color(0xFF6B4254),
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.6,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Unknown Player',
                        style: GoogleFonts.manrope(
                          color: const Color(0xFF351020),
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Meet someone unexpected.',
                        style: GoogleFonts.manrope(
                          color: const Color(0xFF6B4254),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Image.asset(
                  'assets/images/mode_masks.png',
                  width: 80,
                  height: 68,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Header wave clipper creating the flat baseline and upward sweep
class _HeaderWaveClipper extends CustomClipper<Path> {
  const _HeaderWaveClipper();

  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height);
    path.lineTo(size.width * 0.54, size.height);
    path.cubicTo(
      size.width * 0.72,
      size.height,
      size.width * 0.88,
      size.height * 0.74,
      size.width,
      size.height * 0.44,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
