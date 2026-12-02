import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../state/settings_controller.dart';
import '../widgets/luxury_motion.dart';
import 'game_mode_screen.dart';
import 'jenga_game_screen.dart';
import 'online_entry_screen.dart';
import 'roleplay_game_screen.dart';
import 'settings_screen.dart';
import 'truth_dare_screen.dart';

enum GameCategory {
  truthAndDare,
  jenga,
  roleplay,
}

/// Screen 5: Game Category Select (Figma Exact Match)
/// - Background: #F7EEDC (Cream)
/// - Top wave section: Dark wine gradient (#381022 to #220815)
/// - 3D Padlock heart graphic overlapping the wave
/// - Card 1 (Rose #F0BDCA): Truth & Dare (3D dice sticker)
/// - Card 2 (Sage Green #E2E6B1): Jenga Challenge (3D jenga tower sticker)
/// - Card 3 (Lavender #E0D8ED): Roleplay (3D masquerade masks sticker)
/// - Pill button: "Let’s play [Category]" with diagonal arrow
class GameCategoryScreen extends StatefulWidget {
  const GameCategoryScreen({
    super.key,
    required this.gameMode,
  });

  final AppGameMode gameMode;

  @override
  State<GameCategoryScreen> createState() => _GameCategoryScreenState();
}

class _GameCategoryScreenState extends State<GameCategoryScreen> {
  GameCategory _selectedCategory = GameCategory.truthAndDare;

  bool get isLongDistance => widget.gameMode == AppGameMode.longDistance;

  void _selectAndPlay(BuildContext context, GameCategory category) {
    setState(() => _selectedCategory = category);
    _onPlayPressed(context);
  }

  void _onPlayPressed(BuildContext context) {
    final settings = context.read<SettingsController>();
    settings.tap();

    switch (_selectedCategory) {
      case GameCategory.truthAndDare:
        if (isLongDistance) {
          Navigator.push(
            context,
            luxuryRoute(const OnlineEntryScreen()),
          );
        } else {
          Navigator.push(
            context,
            luxuryRoute(const TruthDareScreen()),
          );
        }
        break;

      case GameCategory.jenga:
        Navigator.push(
          context,
          luxuryRoute(JengaGameScreen(isLongDistance: isLongDistance)),
        );
        break;

      case GameCategory.roleplay:
        Navigator.push(
          context,
          luxuryRoute(RoleplayGameScreen(isLongDistance: isLongDistance)),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final modeLabel = isLongDistance ? 'Long Distance' : 'Saath Baithe';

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
                                  onTap: () {
                                    context.read<SettingsController>().tap();
                                    Navigator.push(
                                      context,
                                      luxuryRoute(const SettingsScreen()),
                                    );
                                  },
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

                            // Headline: "Pick your\nkind of fun."
                            RichText(
                              text: TextSpan(
                                children: <TextSpan>[
                                  TextSpan(
                                    text: 'Pick your\n',
                                    style: GoogleFonts.manrope(
                                      color: Colors.white,
                                      fontSize: 34,
                                      fontWeight: FontWeight.w800,
                                      height: 1.15,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  TextSpan(
                                    text: 'kind of fun.',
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
                                'One night. So many possibilities.',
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

                // 3D Padlock Sticker sitting over the curve on the right (Figma Image 10)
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

            // Scrollable Category Cards (Cream Section)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    // Card 1: Truth & Dare (Rose)
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 50),
                      child: _buildTruthDareCard(
                        isSelected: _selectedCategory == GameCategory.truthAndDare,
                        onTap: () => _selectAndPlay(context, GameCategory.truthAndDare),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Card 2: Jenga Challenge (Sage Green)
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 120),
                      child: _buildJengaCard(
                        isSelected: _selectedCategory == GameCategory.jenga,
                        onTap: () => _selectAndPlay(context, GameCategory.jenga),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Card 3: Roleplay (Lavender)
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 190),
                      child: _buildRoleplayCard(
                        isSelected: _selectedCategory == GameCategory.roleplay,
                        onTap: () => _selectAndPlay(context, GameCategory.roleplay),
                      ),
                    ),

                    const Spacer(),

                    // Footer: Mode & Change Mode Link
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      behavior: HitTestBehavior.opaque,
                      child: Center(
                        child: Text.rich(
                          TextSpan(
                            children: <TextSpan>[
                              TextSpan(
                                text: '$modeLabel • 2 players • ',
                                style: const TextStyle(
                                  color: Color(0xFF8A7E72),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              const TextSpan(
                                text: 'Change mode',
                                style: TextStyle(
                                  color: Color(0xFF351020),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ],
                          ),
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

  Widget _buildTruthDareCard({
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
            colors: <Color>[Color(0xFFF6CAD6), Color(0xFFE9B1C0)],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? const Color(0xFF351020) : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: <Widget>[
            // Row with Left Text and Right Sticker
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
                        'THE ICEBREAKER',
                        style: GoogleFonts.manrope(
                          color: const Color(0xFF6B3B4C),
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Truth & Dare',
                        style: GoogleFonts.bodoniModa(
                          color: const Color(0xFF351020),
                          fontSize: 27,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Honest answers.\nBold little dares.',
                        style: GoogleFonts.manrope(
                          color: const Color(0xFF5A2C3C),
                          fontSize: 12.5,
                          height: 1.35,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Image.asset(
                  'assets/images/category_dice.png',
                  width: 92,
                  height: 92,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                ),
              ],
            ),

            // Arrow pill on top right
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: const Color(0xFF351020).withValues(alpha: 0.14),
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

  Widget _buildJengaCard({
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
            colors: <Color>[Color(0xFFEBEEBE), Color(0xFFD8DDA4)],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? const Color(0xFF351020) : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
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
                        'A LITTLE SUSPENSE',
                        style: GoogleFonts.manrope(
                          color: const Color(0xFF5E6437),
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Jenga Challenge',
                        style: GoogleFonts.bodoniModa(
                          color: const Color(0xFF351020),
                          fontSize: 27,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Every number has a twist.',
                        style: GoogleFonts.manrope(
                          color: const Color(0xFF52582B),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Image.asset(
                  'assets/images/category_jenga_tower.png',
                  width: 65,
                  height: 98,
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
                  color: const Color(0xFF351020).withValues(alpha: 0.14),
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

  Widget _buildRoleplayCard({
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
            colors: <Color>[Color(0xFFEAE3F5), Color(0xFFD5CCE6)],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? const Color(0xFF351020) : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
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
                        'LET IMAGINATION LEAD',
                        style: GoogleFonts.manrope(
                          color: const Color(0xFF574A6E),
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Roleplay',
                        style: GoogleFonts.bodoniModa(
                          color: const Color(0xFF351020),
                          fontSize: 27,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'New characters. Your story.',
                        style: GoogleFonts.manrope(
                          color: const Color(0xFF4A3C63),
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
                  width: 85,
                  height: 72,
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
                  color: const Color(0xFF351020).withValues(alpha: 0.14),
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
