import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../state/settings_controller.dart';
import '../widgets/luxury_motion.dart';
import 'age_gate_screen.dart';
import 'game_mode_screen.dart';

/// Screen 2: Welcome / Luxury Landing Screen (Full Screen Responsive)
/// Exact match to design without any letterboxing or side borders.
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

    bool ageOk = false;
    try {
      final settings = context.read<SettingsController>();
      settings.tap();
      ageOk = settings.ageConfirmed;
    } catch (_) {}

    Navigator.of(context).push(
      luxuryRoute(
        ageOk ? const GameModeSelectScreen() : const AgeVerificationScreen(),
      ),
    );
  }

  Future<void> _openPrivacyPolicy() async {
    final uri = Uri.parse(
      'https://github.com/Virusboot/SinPlay/blob/main/PRIVACY_POLICY.md',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: dark,
      body: DecoratedBox(
        decoration: const BoxDecoration(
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
        child: SafeArea(
          top: true,
          bottom: false,
          child: ResponsiveFrame(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final screenH = MediaQuery.sizeOf(context).height;
                final diceBoxH = (screenH * 0.28).clamp(200.0, 270.0);
                final diceSize = (diceBoxH * 0.78).clamp(160.0, 215.0);

                return SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                // Top Tagline & 18+ Badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'A LITTLE PLAY. A LOT OF SPARK.',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.manrope(
                          color: gold,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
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
                        border: Border.all(
                          color: const Color(0xFFB58B9A),
                          width: 0.8,
                        ),
                        borderRadius: BorderRadius.circular(16),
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
                  ],
                ),

                const SizedBox(height: 24),

                // Headline: Less scrolling. (Manrope) & More connection. (Bodoni Moda)
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: 'Less scrolling.\n',
                        style: GoogleFonts.manrope(
                          color: cream,
                          fontSize: 36,
                          height: 1.12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.8,
                        ),
                      ),
                      TextSpan(
                        text: 'More connection.',
                        style: GoogleFonts.bodoniModa(
                          color: gold,
                          fontSize: 36,
                          height: 1.12,
                          fontStyle: FontStyle.italic,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(flex: 1),

                // Center Illustration with Concentric Rings + 3D Transparent Dice Sticker
                Center(
                  child: SizedBox(
                    width: 310,
                    height: diceBoxH,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        CustomPaint(
                          size: Size(310, diceBoxH),
                          painter: const _ConcentricRingsPainter(),
                        ),
                        Container(
                          width: diceSize * 0.88,
                          height: diceSize * 0.88,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                const Color(0xFFD94868).withValues(alpha: 0.28),
                                const Color(0xFFE9D394).withValues(alpha: 0.08),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                        FloatingSticker(
                          amplitude: 5.5,
                          child: Image.asset(
                            'assets/images/onboarding_dice.png',
                            width: diceSize,
                            height: diceSize,
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.high,
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 0,
                          child: Transform.rotate(
                            angle: 0.19,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: cream,
                                borderRadius: BorderRadius.circular(24),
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
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const Spacer(flex: 1),

                // Description
                Text(
                  'Break the ice, take a chance, and make\ntonight a story worth telling.',
                  style: GoogleFonts.manrope(
                    color: cream,
                    fontSize: 15,
                    height: 1.35,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 8),

                Text(
                  'TOGETHER OR MILES APART',
                  style: GoogleFonts.manrope(
                    color: const Color(0xFFC8AEB8),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.4,
                  ),
                ),

                const SizedBox(height: 16),

                // Start Game CTA Button
                TactileTap(
                  onTap: () => _onStartPressed(context),
                  child: Container(
                    height: 60,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFFF3DFA0),
                          Color(0xFFE2C578),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(40),
                      boxShadow: [
                        BoxShadow(
                          color: gold.withValues(alpha: 0.25),
                          blurRadius: 20,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            'Start Game',
                            style: GoogleFonts.manrope(
                              color: const Color(0xFF260C17),
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ),
                        Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            color: Color(0xFF280C19),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.north_east,
                            color: gold,
                            size: 22,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Terms Notice (Tappable)
                Center(
                  child: GestureDetector(
                    onTap: _openPrivacyPolicy,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text(
                        'By continuing, you agree to our Terms & Privacy.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.manrope(
                          color: const Color(0xFFC3A7B2),
                          fontSize: 11.5,
                          decoration: TextDecoration.underline,
                          decorationColor: const Color(0x66C3A7B2),
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: max(32.0, MediaQuery.of(context).padding.bottom + 18)),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Backward compatibility alias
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

    canvas.drawCircle(center, 150, ringPaint);
    canvas.drawCircle(center, 115, ringPaint);
    canvas.drawCircle(center, 80, ringPaint);

    // Decorative constellation stars matching Figma
    _drawStar(canvas, Offset(size.width * 0.53, size.height * 0.18), 13);
    _drawStar(canvas, Offset(size.width * 0.72, size.height * 0.36), 9);
    _drawStar(canvas, Offset(size.width * 0.18, size.height * 0.58), 10);
    _drawStar(canvas, Offset(size.width * 0.70, size.height * 0.70), 8);
    _drawStar(canvas, Offset(size.width * 0.26, size.height * 0.76), 7);

    _drawSparkle(canvas, Offset(size.width * 0.52, size.height * 0.22));
    _drawSparkle(canvas, Offset(size.width * 0.17, size.height * 0.58));
    _drawSparkle(canvas, Offset(size.width * 0.72, size.height * 0.44));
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
        center.dx,
        center.dy + 13,
      )
      ..quadraticBezierTo(
        center.dx - 3,
        center.dy - 3,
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
