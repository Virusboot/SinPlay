import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../state/settings_controller.dart';
import 'game_category_screen.dart';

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

  void _onContinue(BuildContext context) {
    final settings = context.read<SettingsController>();
    settings.tap();

    if (_selectedMode == AppGameMode.unknown) {
      _showUnknownComingSoonDialog(context);
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => GameCategoryScreen(gameMode: _selectedMode),
      ),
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
    final settings = context.watch<SettingsController>();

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

                            // Headline: "Good vibes.\nGrown-ups only." (Figma exact match)
                            RichText(
                              text: TextSpan(
                                children: <TextSpan>[
                                  const TextSpan(
                                    text: 'Good vibes.\n',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 36,
                                      fontWeight: FontWeight.w800,
                                      height: 1.15,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  TextSpan(
                                    text: 'Grown-ups only.',
                                    style: GoogleFonts.playfairDisplay(
                                      color: const Color(0xFFE8D3A7),
                                      fontSize: 36,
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
                              "SinPlay is for adults aged 18 and over.\nLet's make sure you're in the right place.",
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

                // 3D Padlock Sticker sitting over the curve on the right (Figma Image 9)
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

            // Scrollable Mode Cards (Cream Section)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    // Card 1: Saath Baithe (Together)
                    _buildTogetherCard(
                      isSelected: _selectedMode == AppGameMode.together,
                      onTap: () {
                        settings.tap();
                        setState(() => _selectedMode = AppGameMode.together);
                      },
                    ),

                    const SizedBox(height: 14),

                    // Card 2: Long Distance
                    _buildLongDistanceCard(
                      isSelected: _selectedMode == AppGameMode.longDistance,
                      onTap: () {
                        settings.tap();
                        setState(() => _selectedMode = AppGameMode.longDistance);
                      },
                    ),

                    const SizedBox(height: 14),

                    // Card 3: Unknown Player (Coming Soon)
                    _buildUnknownCard(
                      isSelected: _selectedMode == AppGameMode.unknown,
                      onTap: () {
                        settings.tap();
                        setState(() => _selectedMode = AppGameMode.unknown);
                      },
                    ),

                    const Spacer(),

                    // Continue Pill Button
                    GestureDetector(
                      onTap: () => _onContinue(context),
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
                                'Continue',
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

                    // Footer Notice
                    const Center(
                      child: Text(
                        'Choose your people. Make your own rules.',
                        style: TextStyle(
                          color: Color(0xFF8A7E72),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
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

  Widget _buildTogetherCard({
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
          color: const Color(0xFF2B0C1A),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected ? const Color(0xFFE8D3A7) : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        'SAATH BAITHE',
                        style: TextStyle(
                          color: Color(0xFFE8D3A7),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Same room.\nShared energy.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        '2–6 players • One device',
                        style: TextStyle(
                          color: Color(0xFFD4AF7A),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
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

            if (isSelected)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEAD8B1),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: CustomPaint(
                      size: Size(13, 13),
                      painter: _CheckmarkDarkPainter(
                        color: Color(0xFF351020),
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

  Widget _buildLongDistanceCard({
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
          color: const Color(0xFFD7E7F2),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected ? const Color(0xFF3A698F) : Colors.transparent,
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
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        'LONG DISTANCE',
                        style: TextStyle(
                          color: Color(0xFF436785),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Miles apart.\nStill connected.',
                        style: TextStyle(
                          color: Color(0xFF1B2A38),
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        '2 players • Video call',
                        style: TextStyle(
                          color: Color(0xFF56748D),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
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

            if (isSelected)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: Color(0xFF2E0C1B),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: CustomPaint(
                      size: Size(13, 13),
                      painter: _CheckmarkDarkPainter(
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

  Widget _buildUnknownCard({
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 130),
        padding: const EdgeInsets.fromLTRB(20, 18, 16, 18),
        decoration: BoxDecoration(
          color: const Color(0xFFF0D2DA),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected ? const Color(0xFF2E0C1B) : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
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
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        'Unknown Player',
                        style: TextStyle(
                          color: Color(0xFF351020),
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Meet someone unexpected.',
                        style: TextStyle(
                          color: Color(0xFF6B4254),
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'COMING SOON',
                        style: TextStyle(
                          color: Color(0xFF351020),
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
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

/// Exact vector painter for Action icon (1).svg (Checkmark):
/// <svg width="16" height="16" viewBox="0 0 16 16" fill="none" ...>
/// <path d="M4 8.00001L6.66667 10.6667L12 5.33334" stroke-width="1.8" .../>
class _CheckmarkDarkPainter extends CustomPainter {
  const _CheckmarkDarkPainter({required this.color});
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
      ..moveTo(4 * scale, 8 * scale)
      ..lineTo(6.66667 * scale, 10.6667 * scale)
      ..lineTo(12 * scale, 5.33334 * scale);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CheckmarkDarkPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Exact vector painter for Action icon (2).svg (Diagonal Arrow):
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
