import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../state/settings_controller.dart';
import 'age_gate_screen.dart';
import 'game_mode_screen.dart';

/// Screen 2: Welcome / Luxury Landing Screen
/// Exact pixel-for-pixel match to user's layout & styling
class WelcomeScreen extends StatelessWidget {
  final VoidCallback? onStartGame;

  const WelcomeScreen({
    super.key,
    this.onStartGame,
  });

  static const cream = Color(0xFFF7EEDC);
  static const gold = Color(0xFFE9D394);
  static const burgundy = Color(0xFF461328);
  static const dark = Color(0xFF180811);

  void _onStartPressed(BuildContext context) {
    if (onStartGame != null) {
      onStartGame!();
      return;
    }

    final settings = context.read<SettingsController>();
    if (!settings.ageConfirmed) {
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
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const GameModeSelectScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: dark,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Center(
            child: FittedBox(
              fit: BoxFit.contain,
              child: SizedBox(
                width: 390,
                height: 844,
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    // Background: Exact Radial Gradient
                    const Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: Alignment(-0.65, -0.1),
                            radius: 1.2,
                            colors: [
                              Color(0xFF54182F),
                              Color(0xFF310D1D),
                              Color(0xFF180811),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Header tagline
                    Positioned(
                      left: 24,
                      top: 76,
                      child: Text(
                        'A LITTLE PLAY. A LOT OF SPARK.',
                        style: GoogleFonts.manrope(
                          color: gold,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),

                    // 18+ badge
                    Positioned(
                      right: 25,
                      top: 63,
                      child: Container(
                        width: 42,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: const Color(0xFFB58B9A),
                            width: 0.8,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '18+',
                          style: GoogleFonts.manrope(
                            color: cream,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    // Main heading: Less scrolling. (Manrope) & More connection. (Bodoni Moda)
                    Positioned(
                      left: 24,
                      top: 120,
                      child: Text(
                        'Less scrolling.',
                        style: GoogleFonts.manrope(
                          color: cream,
                          fontSize: 38,
                          height: 1.12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -1.8,
                        ),
                      ),
                    ),

                    Positioned(
                      left: 24,
                      top: 168,
                      child: Text(
                        'More connection.',
                        style: GoogleFonts.bodoniModa(
                          color: gold,
                          fontSize: 40,
                          height: 1.1,
                          fontStyle: FontStyle.italic,
                          letterSpacing: -1.7,
                        ),
                      ),
                    ),

                    // Dice and decorative illustration (Concentric rings + 3D transparent dice sticker)
                    Positioned(
                      left: 0,
                      top: 220,
                      width: 390,
                      height: 380,
                      child: Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          const CustomPaint(
                            size: Size(390, 380),
                            painter: _ConcentricRingsPainter(),
                          ),
                          Center(
                            child: Image.asset(
                              'assets/images/onboarding_dice.png',
                              width: 230,
                              height: 230,
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.high,
                            ),
                          ),
                          Positioned(
                            left: 255,
                            top: 248,
                            child: Image.asset(
                              'assets/images/mode_hearts.png',
                              width: 88,
                              height: 62,
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.high,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Speech bubble rotated over dice
                    Positioned(
                      left: 223,
                      top: 294,
                      width: 139,
                      height: 68,
                      child: Transform.rotate(
                        angle: 0.19,
                        child: Container(
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: cream,
                            borderRadius: BorderRadius.circular(40),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.25),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Text(
                            'MAKE TONIGHT\nA GOOD STORY',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.manrope(
                              color: const Color(0xFF35111F),
                              fontSize: 10,
                              height: 1.2,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Description
                    Positioned(
                      left: 24,
                      top: 620,
                      width: 340,
                      child: Text(
                        'Break the ice, take a chance, and make\n'
                        'tonight a story worth telling.',
                        style: GoogleFonts.manrope(
                          color: cream,
                          fontSize: 15,
                          height: 1.35,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),

                    Positioned(
                      left: 24,
                      top: 669,
                      child: Text(
                        'TOGETHER OR MILES APART',
                        style: GoogleFonts.manrope(
                          color: const Color(0xFFC8AEB8),
                          fontSize: 9,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                    // Start game button
                    Positioned(
                      left: 24,
                      top: 709,
                      width: 342,
                      height: 64,
                      child: Material(
                        color: gold,
                        borderRadius: BorderRadius.circular(40),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(40),
                          onTap: () => _onStartPressed(context),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Positioned(
                                left: 24,
                                child: Text(
                                  'Start Game',
                                  style: GoogleFonts.manrope(
                                    color: const Color(0xFF260C17),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Positioned(
                                right: 12,
                                child: Container(
                                  width: 46,
                                  height: 46,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF280C19),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.north_east,
                                    color: gold,
                                    size: 25,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Terms
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 792,
                      child: Text(
                        'By continuing, you agree to our Terms & Privacy.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.manrope(
                          color: const Color(0xFFC3A7B2),
                          fontSize: 10,
                        ),
                      ),
                    ),

                    // Bottom gesture indicator
                    Positioned(
                      bottom: 17,
                      left: 139,
                      child: Container(
                        width: 112,
                        height: 4,
                        decoration: BoxDecoration(
                          color: cream,
                          borderRadius: BorderRadius.circular(10),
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
}

/// Backward compatibility alias so existing routers and tests work seamlessly
typedef StartGameScreen = WelcomeScreen;

// --------------------------------------------------
// BACKGROUND RINGS & STARS PAINTER
// --------------------------------------------------

class _ConcentricRingsPainter extends CustomPainter {
  const _ConcentricRingsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final ringPaint = Paint()
      ..color = const Color(0xFFB67B90).withValues(alpha: 0.17)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final center = Offset(size.width * 0.5, size.height * 0.5);

    canvas.drawCircle(center, 162, ringPaint);
    canvas.drawCircle(center, 130, ringPaint);

    // Decorative constellation stars matching Figma
    _drawStar(canvas, const Offset(207, 84), 13);
    _drawStar(canvas, const Offset(260, 139), 9);
    _drawStar(canvas, const Offset(80, 220), 10);
    _drawStar(canvas, const Offset(260, 240), 8);
    _drawStar(canvas, const Offset(108, 272), 7);

    _drawSparkle(canvas, const Offset(202, 99));
    _drawSparkle(canvas, const Offset(76, 220));
    _drawSparkle(canvas, const Offset(261, 166));
  }

  void _drawStar(Canvas canvas, Offset center, double radius) {
    final paint = Paint()
      ..color = const Color(0xFFDCCFC0).withValues(alpha: 0.75)
      ..strokeWidth = 0.8;

    canvas.drawLine(
      Offset(center.dx - radius, center.dy),
      Offset(center.dx + radius, center.dy),
      paint,
    );

    canvas.drawLine(
      Offset(center.dx, center.dy - radius),
      Offset(center.dx, center.dy + radius),
      paint,
    );

    canvas.drawCircle(
      center,
      2,
      Paint()..color = Colors.white,
    );
  }

  void _drawSparkle(Canvas canvas, Offset center) {
    final path = Path()
      ..moveTo(center.dx, center.dy - 13)
      ..quadraticBezierTo(
        center.dx + 3,
        center.dy - 3,
        center.dx + 13,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx + 3,
        center.dy + 3,
        center.dx,
        center.dy + 13,
      )
      ..quadraticBezierTo(
        center.dx - 3,
        center.dy + 3,
        center.dx - 13,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx - 3,
        center.dy - 3,
        center.dx,
        center.dy - 13,
      );

    canvas.drawPath(
      path,
      Paint()..color = const Color(0xFFE9E1D5),
    );
  }

  @override
  bool shouldRepaint(covariant _ConcentricRingsPainter oldDelegate) => false;
}
