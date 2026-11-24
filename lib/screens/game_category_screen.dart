import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../state/settings_controller.dart';
import 'game_mode_screen.dart';
import 'jenga_game_screen.dart';
import 'online_entry_screen.dart';
import 'roleplay_game_screen.dart';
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

  String get _buttonText {
    switch (_selectedCategory) {
      case GameCategory.truthAndDare:
        return 'Let’s play Truth & Dare';
      case GameCategory.jenga:
        return 'Let’s play Jenga Challenge';
      case GameCategory.roleplay:
        return 'Let’s play Roleplay';
    }
  }

  void _onPlayPressed(BuildContext context) {
    final settings = context.read<SettingsController>();
    settings.tap();

    switch (_selectedCategory) {
      case GameCategory.truthAndDare:
        if (isLongDistance) {
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => const OnlineEntryScreen(),
            ),
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => const TruthDareScreen(),
            ),
          );
        }
        break;

      case GameCategory.jenga:
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => JengaGameScreen(isLongDistance: isLongDistance),
          ),
        );
        break;

      case GameCategory.roleplay:
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => RoleplayGameScreen(isLongDistance: isLongDistance),
          ),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.read<SettingsController>();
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
                            constraints: const BoxConstraints(minHeight: 270),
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
                        padding: const EdgeInsets.fromLTRB(24, 12, 24, 36),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            // Top Bar: "A LITTLE PLAY. A LOT OF SPARK." & "18+" badge
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                const Expanded(
                                  child: Text(
                                    'A LITTLE PLAY. A LOT OF SPARK.',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Color(0xFFD4AF7A),
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.4,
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
                                  child: const Text(
                                    '18+',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.5,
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
                                  const TextSpan(
                                    text: 'Pick your\n',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 34,
                                      fontWeight: FontWeight.w800,
                                      height: 1.15,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  TextSpan(
                                    text: 'kind of fun.',
                                    style: GoogleFonts.playfairDisplay(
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

                            // Subtitle
                            Text(
                              'One night. So many possibilities.',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 13.5,
                                height: 1.45,
                                fontWeight: FontWeight.w400,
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
                  bottom: -9,
                  right: 20,
                  child: Image.asset(
                    'assets/images/padlock_sticker.png',
                    width: 100,
                    height: 100,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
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
                    _buildTruthDareCard(
                      isSelected: _selectedCategory == GameCategory.truthAndDare,
                      onTap: () {
                        settings.tap();
                        setState(() => _selectedCategory = GameCategory.truthAndDare);
                      },
                    ),

                    const SizedBox(height: 14),

                    // Card 2: Jenga Challenge (Sage Green)
                    _buildJengaCard(
                      isSelected: _selectedCategory == GameCategory.jenga,
                      onTap: () {
                        settings.tap();
                        setState(() => _selectedCategory = GameCategory.jenga);
                      },
                    ),

                    const SizedBox(height: 14),

                    // Card 3: Roleplay (Lavender)
                    _buildRoleplayCard(
                      isSelected: _selectedCategory == GameCategory.roleplay,
                      onTap: () {
                        settings.tap();
                        setState(() => _selectedCategory = GameCategory.roleplay);
                      },
                    ),

                    const Spacer(),

                    // "Let's play ..." CTA Pill Button
                    GestureDetector(
                      onTap: () => _onPlayPressed(context),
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
                            Expanded(
                              child: Text(
                                _buttonText,
                                style: const TextStyle(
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
                                  painter: _ArrowDarkPainter(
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
                    SizedBox(height: max(16.0, MediaQuery.of(context).padding.bottom)),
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
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 140),
        padding: const EdgeInsets.fromLTRB(20, 18, 16, 18),
        decoration: BoxDecoration(
          color: const Color(0xFFF0BDCA),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected ? const Color(0xFF351020) : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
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
                      const Text(
                        'THE ICEBREAKER',
                        style: TextStyle(
                          color: Color(0xFF6B3B4C),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Truth & Dare',
                        style: GoogleFonts.playfairDisplay(
                          color: const Color(0xFF351020),
                          fontSize: 27,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Honest answers.\nBold little dares.',
                        style: TextStyle(
                          color: Color(0xFF5A2C3C),
                          fontSize: 12,
                          height: 1.3,
                          fontWeight: FontWeight.w400,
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

            // Checkmark Badge on top right
            if (isSelected)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: Color(0xFF351020),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: CustomPaint(
                      size: Size(13, 13),
                      painter: _CheckmarkCreamPainter(
                        color: Color(0xFFF7EEDC),
                      ),
                    ),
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
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 140),
        padding: const EdgeInsets.fromLTRB(20, 18, 16, 18),
        decoration: BoxDecoration(
          color: const Color(0xFFE2E6B1),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected ? const Color(0xFF351020) : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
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
                      const Text(
                        'A LITTLE SUSPENSE',
                        style: TextStyle(
                          color: Color(0xFF5E6437),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Jenga Challenge',
                        style: GoogleFonts.playfairDisplay(
                          color: const Color(0xFF351020),
                          fontSize: 27,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Every number has a twist.',
                        style: TextStyle(
                          color: Color(0xFF52582B),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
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

            if (isSelected)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: Color(0xFF351020),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: CustomPaint(
                      size: Size(13, 13),
                      painter: _CheckmarkCreamPainter(
                        color: Color(0xFFF7EEDC),
                      ),
                    ),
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
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 140),
        padding: const EdgeInsets.fromLTRB(20, 18, 16, 18),
        decoration: BoxDecoration(
          color: const Color(0xFFE0D8ED),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected ? const Color(0xFF351020) : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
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
                      const Text(
                        'LET IMAGINATION LEAD',
                        style: TextStyle(
                          color: Color(0xFF574A6E),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Roleplay',
                        style: GoogleFonts.playfairDisplay(
                          color: const Color(0xFF351020),
                          fontSize: 27,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'New characters. Your story.',
                        style: TextStyle(
                          color: Color(0xFF4A3C63),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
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

            if (isSelected)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: Color(0xFF351020),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: CustomPaint(
                      size: Size(13, 13),
                      painter: _CheckmarkCreamPainter(
                        color: Color(0xFFF7EEDC),
                      ),
                    ),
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

/// Exact vector painter for Action icon-1.svg (Checkmark in cream):
/// <svg width="17" height="17" viewBox="0 0 17 17" fill="none" ...>
/// <path d="M4.25 8.49999L7.08333 11.3333L12.75 5.66666" stroke-width="1.8" .../>
class _CheckmarkCreamPainter extends CustomPainter {
  const _CheckmarkCreamPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 17.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.8 * scale
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(4.25 * scale, 8.49999 * scale)
      ..lineTo(7.08333 * scale, 11.3333 * scale)
      ..lineTo(12.75 * scale, 5.66666 * scale);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CheckmarkCreamPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Exact vector painter for Action icon.svg (Diagonal Arrow):
/// <svg width="22" height="22" viewBox="0 0 22 22" fill="none" ...>
/// <path d="M5.5 16.5L16.5 5.5M16.5 16.5V5.5H5.5" stroke-width="1.8" .../>
class _ArrowDarkPainter extends CustomPainter {
  const _ArrowDarkPainter({required this.color});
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
      ..moveTo(5.5 * scale, 16.5 * scale)
      ..lineTo(16.5 * scale, 5.5 * scale)
      ..moveTo(16.5 * scale, 16.5 * scale)
      ..lineTo(16.5 * scale, 5.5 * scale)
      ..lineTo(5.5 * scale, 5.5 * scale);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ArrowDarkPainter oldDelegate) =>
      oldDelegate.color != color;
}
