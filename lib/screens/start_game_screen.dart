import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../state/settings_controller.dart';
import 'age_gate_screen.dart';
import 'game_mode_screen.dart';
import 'settings_screen.dart';

/// Screen 2: Luxury Landing / Onboarding Screen
/// Matches the reference design pixel-for-pixel:
/// - Background: linear-gradient(90deg, #461328 0%, #1B0912 100%)
/// - Headline: "Less scrolling.\nMore connection."
/// - Center: Concentric rings + 3D dice & romance stickers
/// - Button: Pill button with diagonal action arrow icon
class StartGameScreen extends StatelessWidget {
  const StartGameScreen({super.key});

  void _onStartPressed(BuildContext context) {
    final settings = context.read<SettingsController>();
    if (!settings.ageConfirmed) {
      // Step 3: 18+ Verification required
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => AgeGateScreen(
            onPassed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => const GameModeSelectScreen(),
                ),
              );
            },
          ),
        ),
      );
    } else {
      // Step 4: Game Mode Select
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const GameModeSelectScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          // Exact CSS gradient: linear-gradient(90deg, #461328 0%, #1B0912 100%)
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: <Color>[
              Color(0xFF461328),
              Color(0xFF1B0912),
            ],
          ),
        ),
        child: SafeArea(
          top: true,
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Top Bar: "A LITTLE PLAY. A LOT OF SPARK." & 18+ Badge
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
                          letterSpacing: 1.6,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => const SettingsScreen(),
                          ),
                        );
                      },
                      child: Container(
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
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Headline: "Less scrolling.\nMore connection."
                RichText(
                  text: TextSpan(
                    children: <TextSpan>[
                      const TextSpan(
                        text: 'Less scrolling.\n',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 38,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                          letterSpacing: -0.5,
                        ),
                      ),
                      TextSpan(
                        text: 'More connection.',
                        style: GoogleFonts.playfairDisplay(
                          color: const Color(0xFFE8D3A7),
                          fontSize: 38,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w400,
                          height: 1.15,
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(flex: 1),

                // Center Illustration with Concentric Orbital Hairline Rings & Stickers
                Center(
                  child: CustomPaint(
                    painter: const _ConcentricRingsPainter(),
                    child: SizedBox(
                      width: 320,
                      height: screenHeight < 700 ? 250 : 290,
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: <Widget>[
                          // 3D Dice with Constellation Stars
                          Image.asset(
                            'assets/images/onboarding_dice.png',
                            width: 220,
                            height: 220,
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.high,
                          ),

                          // Top-Right Cream Speech Bubble Sticker
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF7EEDC),
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.25),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Text(
                                'MAKE TONIGHT\nA GOOD STORY',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color(0xFF220815),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  height: 1.25,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ),
                          ),

                          // Bottom-Right 3D Interlocking Hearts Sticker
                          Positioned(
                            bottom: 24,
                            right: 4,
                            child: Image.asset(
                              'assets/images/mode_hearts.png',
                              width: 90,
                              height: 64,
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.high,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const Spacer(flex: 1),

                // Description
                Text(
                  'Break the ice, take a chance, and make tonight a story worth telling.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 15,
                    height: 1.45,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 8),

                // Mode pill label
                Text(
                  'TOGETHER OR MILES APART',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.45),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.8,
                  ),
                ),

                const SizedBox(height: 24),

                // Big Pill CTA Button: "Start Game" with diagonal Action Icon
                GestureDetector(
                  onTap: () => _onStartPressed(context),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    height: 60,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAD8B1),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: <Widget>[
                        const SizedBox(width: 18),
                        const Expanded(
                          child: Text(
                            'Start Game',
                            style: TextStyle(
                              color: Color(0xFF1B0912),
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
                            color: Color(0xFF1B0912),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: CustomPaint(
                              size: Size(20, 20),
                              painter: _ActionArrowPainter(
                                color: Color(0xFFEAD8B1),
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
                Center(
                  child: Text(
                    'By continuing, you agree to our Terms & Privacy.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.45),
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                SizedBox(height: max(16.0, MediaQuery.of(context).padding.bottom)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Custom painter for the concentric orbital background rings
class _ConcentricRingsPainter extends CustomPainter {
  const _ConcentricRingsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.5);
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.045)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Draw concentric circles
    canvas.drawCircle(center, 70, paint);
    canvas.drawCircle(center, 110, paint);
    canvas.drawCircle(center, 150, paint);
    canvas.drawCircle(center, 190, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Exact vector painter for the user's Action icon.svg:
/// <svg width="22" height="22" viewBox="0 0 22 22" fill="none" ...>
/// <path d="M5.5 16.5L16.5 5.5M16.5 16.5V5.5H5.5" stroke-width="1.8" .../>
class _ActionArrowPainter extends CustomPainter {
  const _ActionArrowPainter({required this.color});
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
  bool shouldRepaint(covariant _ActionArrowPainter oldDelegate) =>
      oldDelegate.color != color;
}
