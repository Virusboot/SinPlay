import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../state/settings_controller.dart';
import 'game_mode_screen.dart';

/// Screen 3: Age Verification Screen
/// Exact pixel-for-pixel match to user's layout & styling
class AgeVerificationScreen extends StatefulWidget {
  final VoidCallback? onContinue;
  final VoidCallback? onPassed;

  const AgeVerificationScreen({
    super.key,
    this.onContinue,
    this.onPassed,
  });

  @override
  State<AgeVerificationScreen> createState() => _AgeVerificationScreenState();
}

class _AgeVerificationScreenState extends State<AgeVerificationScreen> {
  static const maroon = Color(0xFF35101F);
  static const cream = Color(0xFFF7EEDC);
  static const gold = Color(0xFFE9D38F);

  final dayController = TextEditingController(text: '24');
  final monthController = TextEditingController(text: '06');
  final yearController = TextEditingController(text: '2000');

  bool isAdultConfirmed = true;
  bool termsAccepted = true;

  @override
  void dispose() {
    dayController.dispose();
    monthController.dispose();
    yearController.dispose();
    super.dispose();
  }

  void confirmAge() {
    final day = int.tryParse(dayController.text);
    final month = int.tryParse(monthController.text);
    final year = int.tryParse(yearController.text);

    if (!isAdultConfirmed || !termsAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please accept both confirmations.'),
        ),
      );
      return;
    }

    if (day == null ||
        month == null ||
        year == null ||
        day < 1 ||
        day > 31 ||
        month < 1 ||
        month > 12 ||
        year < 1900 ||
        year > DateTime.now().year) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid date of birth.')),
      );
      return;
    }

    final birthDate = DateTime(year, month, day);

    if (birthDate.year != year ||
        birthDate.month != month ||
        birthDate.day != day) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid date of birth.')),
      );
      return;
    }

    final today = DateTime.now();
    int age = today.year - birthDate.year;

    if (today.month < birthDate.month ||
        (today.month == birthDate.month && today.day < birthDate.day)) {
      age--;
    }

    if (age < 18) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You must be 18 or older to continue.'),
        ),
      );
      return;
    }

    // Persist confirmation in settings
    try {
      context.read<SettingsController>().confirmAge();
    } catch (_) {}

    if (widget.onContinue != null) {
      widget.onContinue!();
    } else if (widget.onPassed != null) {
      widget.onPassed!();
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => const GameModeSelectScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        top: false,
        bottom: false,
        child: LayoutBuilder(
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
                      // Cream background
                      const Positioned.fill(
                        child: ColoredBox(color: cream),
                      ),

                      // Maroon curved header
                      Positioned.fill(
                        child: CustomPaint(
                          painter: HeaderBackgroundPainter(),
                        ),
                      ),

                      // Status bar
                      Positioned(
                        left: 24,
                        top: 22,
                        child: Text(
                          '9:41',
                          style: GoogleFonts.manrope(
                            color: cream,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      const Positioned(
                        right: 25,
                        top: 23,
                        child: Row(
                          children: [
                            Icon(
                              Icons.circle,
                              color: cream,
                              size: 10,
                            ),
                            SizedBox(width: 5),
                            Icon(
                              Icons.battery_5_bar,
                              color: cream,
                              size: 17,
                            ),
                          ],
                        ),
                      ),

                      // Tagline
                      Positioned(
                        left: 24,
                        top: 76,
                        child: Text(
                          'A LITTLE PLAY. A LOT OF SPARK.',
                          style: GoogleFonts.manrope(
                            color: const Color(0xFFE9D394),
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      // 18+ Badge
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
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '18+',
                            style: GoogleFonts.manrope(
                              color: cream,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ),

                      // Heading: Good vibes. (Manrope) & Grown-ups only. (Bodoni Moda)
                      Positioned(
                        left: 24,
                        top: 118,
                        child: Text(
                          'Good vibes.',
                          style: GoogleFonts.manrope(
                            color: cream,
                            fontSize: 38,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -1.4,
                          ),
                        ),
                      ),

                      Positioned(
                        left: 24,
                        top: 165,
                        child: Text(
                          'Grown-ups only.',
                          style: GoogleFonts.bodoniModa(
                            color: gold,
                            fontSize: 39,
                            fontStyle: FontStyle.italic,
                            letterSpacing: -1.5,
                          ),
                        ),
                      ),

                      // Description
                      Positioned(
                        left: 24,
                        top: 236,
                        child: SizedBox(
                          width: 280,
                          child: Text(
                            "SinPlay is for adults aged 18 and over.\n"
                            "Let's make sure you're in the right place.",
                            style: GoogleFonts.manrope(
                              color: const Color(0xFFD4BBC5),
                              fontSize: 13,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ),

                      // 3D Padlock Sticker
                      Positioned(
                        left: 278,
                        top: 232,
                        width: 91,
                        height: 100,
                        child: Image.asset(
                          'assets/images/padlock_sticker.png',
                          width: 91,
                          height: 100,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high,
                          errorBuilder: (_, __, ___) =>
                              const CustomPaint(painter: LockPainter()),
                        ),
                      ),

                      // Section label
                      Positioned(
                        left: 24,
                        top: 343,
                        child: Text(
                          'BEFORE WE BEGIN',
                          style: GoogleFonts.manrope(
                            color: const Color(0xFF806B72),
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      // Date of birth heading
                      Positioned(
                        left: 24,
                        top: 357,
                        child: Text(
                          'Date of birth',
                          style: GoogleFonts.manrope(
                            color: maroon,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                          ),
                        ),
                      ),

                      // Date fields
                      Positioned(
                        left: 24,
                        top: 391,
                        child: Row(
                          children: [
                            _dateField(
                              'DAY',
                              dayController,
                              99,
                              2,
                            ),
                            const SizedBox(width: 12),
                            _dateField(
                              'MONTH',
                              monthController,
                              99,
                              2,
                            ),
                            const SizedBox(width: 12),
                            _dateField(
                              'YEAR',
                              yearController,
                              120,
                              4,
                            ),
                          ],
                        ),
                      ),

                      // Privacy heading
                      Positioned(
                        left: 24,
                        top: 470,
                        child: Text(
                          'Your birthday stays private.\nAlways.',
                          style: GoogleFonts.manrope(
                            color: maroon,
                            fontSize: 20,
                            height: 1.22,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                          ),
                        ),
                      ),

                      // Adult confirmation
                      Positioned(
                        left: 24,
                        top: 542,
                        child: _consentRow(
                          value: isAdultConfirmed,
                          onChanged: (value) {
                            setState(() {
                              isAdultConfirmed = value ?? false;
                            });
                          },
                          text: 'I confirm that I am 18 years or older.',
                          height: 32,
                        ),
                      ),

                      // Terms confirmation
                      Positioned(
                        left: 24,
                        top: 585,
                        child: _consentRow(
                          value: termsAccepted,
                          onChanged: (value) {
                            setState(() {
                              termsAccepted = value ?? false;
                            });
                          },
                          text: 'I agree to the Terms of Service and\n'
                              'Privacy Policy, and to play respectfully.',
                          height: 42,
                        ),
                      ),

                      // Confirm button
                      Positioned(
                        left: 24,
                        top: 709,
                        width: 342,
                        height: 64,
                        child: Material(
                          color: maroon,
                          borderRadius: BorderRadius.circular(40),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(40),
                            onTap: confirmAge,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Positioned(
                                  left: 24,
                                  child: Text(
                                    'Confirm & continue',
                                    style: GoogleFonts.manrope(
                                      color: cream,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  right: 12,
                                  child: Container(
                                    width: 46,
                                    height: 46,
                                    decoration: const BoxDecoration(
                                      color: gold,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.north_east,
                                      color: maroon,
                                      size: 25,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Footer
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 792,
                        child: Text(
                          'You can skip any challenge. Consent comes first.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.manrope(
                            color: const Color(0xFF907A82),
                            fontSize: 10,
                          ),
                        ),
                      ),

                      // Bottom indicator
                      Positioned(
                        bottom: 17,
                        left: 139,
                        child: Container(
                          width: 112,
                          height: 4,
                          decoration: BoxDecoration(
                            color: maroon,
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
      ),
    );
  }

  Widget _dateField(
    String label,
    TextEditingController controller,
    double width,
    int maxLength,
  ) {
    return Container(
      width: width,
      height: 57,
      padding: const EdgeInsets.only(left: 13, right: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFCF7),
        border: Border.all(
          color: const Color(0xFFDCC8B9),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: GoogleFonts.manrope(
              color: const Color(0xFF806B72),
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(
            height: 27,
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              maxLength: maxLength,
              textAlignVertical: TextAlignVertical.center,
              style: GoogleFonts.manrope(
                color: maroon,
                fontSize: 23,
                height: 1,
                fontWeight: FontWeight.w700,
              ),
              decoration: const InputDecoration(
                counterText: '',
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _consentRow({
    required bool value,
    required ValueChanged<bool?> onChanged,
    required String text,
    required double height,
  }) {
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 24,
            height: 24,
            child: Checkbox(
              value: value,
              onChanged: onChanged,
              activeColor: maroon,
              checkColor: cream,
              side: const BorderSide(
                color: maroon,
                width: 1.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
          const SizedBox(width: 12),
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              text,
              style: GoogleFonts.manrope(
                color: maroon,
                fontSize: 12,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Backward compatibility alias
typedef AgeGateScreen = AgeVerificationScreen;

// --------------------------------------------------
// CURVED HEADER BACKGROUND
// --------------------------------------------------

class HeaderBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(390, 0)
      ..lineTo(390, 135)
      ..cubicTo(387, 220, 350, 275, 270, 300)
      ..cubicTo(190, 330, 95, 318, 0, 318)
      ..close();

    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF3B1122),
          Color(0xFF32101E),
        ],
      ).createShader(
        const Rect.fromLTWH(0, 0, 390, 320),
      );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant HeaderBackgroundPainter oldDelegate) {
    return false;
  }
}

// --------------------------------------------------
// 3D PADLOCK ILLUSTRATION FALLBACK
// --------------------------------------------------

class LockPainter extends CustomPainter {
  const LockPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Lock shackle
    final shackle = Path()
      ..moveTo(20, 48)
      ..lineTo(20, 29)
      ..cubicTo(20, 1, 71, 1, 71, 29)
      ..lineTo(71, 48);

    canvas.drawPath(
      shackle,
      Paint()
        ..color = const Color(0xFF7D5C4E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 11
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawPath(
      shackle,
      Paint()
        ..color = const Color(0xFFF6E8D0)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawPath(
      shackle,
      Paint()
        ..color = const Color(0xFFC6A58C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Lock body shadow
    final body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(9, 43, 70, 55),
      const Radius.circular(14),
    );

    canvas.drawRRect(
      body.shift(const Offset(1, 4)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.3)
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          5,
        ),
    );

    // Pink lock body
    canvas.drawRRect(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFA1A3),
            Color(0xFFD94163),
            Color(0xFF9E2444),
          ],
        ).createShader(body.outerRect),
    );

    // Body outline
    canvas.drawRRect(
      body,
      Paint()
        ..color = const Color(0xFFFFD5C9).withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Lock highlight
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(15, 48, 5, 35),
        const Radius.circular(4),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.22),
    );

    // Keyhole
    final keyhole = Paint()..color = const Color(0xFF6C2B2C);

    canvas.drawCircle(
      const Offset(44, 65),
      12,
      Paint()..color = const Color(0xFFE7B878),
    );

    canvas.drawCircle(
      const Offset(44, 65),
      9,
      keyhole,
    );

    canvas.drawCircle(
      const Offset(44, 62),
      3,
      Paint()..color = const Color(0xFFFFE1A7),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(41, 64, 6, 9),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFFFE1A7),
    );

    // Decorative star
    final starPaint = Paint()..color = const Color(0xFFD9C5A0);

    canvas.drawCircle(
      const Offset(83, 11),
      2,
      starPaint,
    );
    canvas.drawLine(
      const Offset(83, 3),
      const Offset(83, 19),
      starPaint,
    );
    canvas.drawLine(
      const Offset(75, 11),
      const Offset(91, 11),
      starPaint,
    );
  }

  @override
  bool shouldRepaint(covariant LockPainter oldDelegate) {
    return false;
  }
}
