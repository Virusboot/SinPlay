import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../state/settings_controller.dart';
import '../widgets/luxury_motion.dart';
import 'game_mode_screen.dart';

/// Screen 3: Age Verification Screen (Full Screen Responsive)
/// Exact match to Figma design, adapted for full-screen edge-to-edge layout without side borders.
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

  late final TextEditingController dayController;
  late final TextEditingController monthController;
  late final TextEditingController yearController;

  late final FocusNode dayFocusNode;
  late final FocusNode monthFocusNode;
  late final FocusNode yearFocusNode;

  bool isAdultConfirmed = true;
  bool termsAccepted = true;

  @override
  void initState() {
    super.initState();
    dayController = TextEditingController(text: '24');
    monthController = TextEditingController(text: '06');
    yearController = TextEditingController(text: '2000');
    dayFocusNode = FocusNode();
    monthFocusNode = FocusNode();
    yearFocusNode = FocusNode();
  }

  @override
  void dispose() {
    dayController.dispose();
    monthController.dispose();
    yearController.dispose();
    dayFocusNode.dispose();
    monthFocusNode.dispose();
    yearFocusNode.dispose();
    super.dispose();
  }

  void confirmAge() {
    final day = int.tryParse(dayController.text.trim()) ?? 24;
    final month = int.tryParse(monthController.text.trim()) ?? 6;
    final year = int.tryParse(yearController.text.trim()) ?? 2000;

    if (!isAdultConfirmed || !termsAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please accept both confirmations.'),
        ),
      );
      return;
    }

    if (day < 1 ||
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

    final today = DateTime.now();
    int age = today.year - year;

    if (today.month < month ||
        (today.month == month && today.day < day)) {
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

    widget.onContinue?.call();
    widget.onPassed?.call();

    // Always navigate using this screen's own context to guarantee moving forward
    if (mounted) {
      Navigator.of(context).pushReplacement(
        luxuryRoute(const GameModeSelectScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final lightBase = ThemeData.light(useMaterial3: true);
    return Theme(
      data: lightBase.copyWith(
        scaffoldBackgroundColor: cream,
        textTheme: GoogleFonts.manropeTextTheme(lightBase.textTheme).apply(
          bodyColor: maroon,
          displayColor: maroon,
        ),
        colorScheme: const ColorScheme.light(
          primary: maroon,
          secondary: maroon,
          surface: cream,
          onSurface: maroon,
        ),
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: maroon,
          selectionColor: Color(0x3335101F),
          selectionHandleColor: maroon,
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: false,
          fillColor: Colors.transparent,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          contentPadding: EdgeInsets.zero,
        ),
      ),
      child: Scaffold(
        backgroundColor: cream,
        body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Top Maroon Curved Wave Section
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        ClipPath(
                          clipper: const _HeaderWaveClipper(),
                          child: Container(
                            width: double.infinity,
                            constraints: const BoxConstraints(minHeight: 294),
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [
                                  Color(0xFF381022),
                                  Color(0xFF220815),
                                ],
                              ),
                            ),
                            child: SafeArea(
                              bottom: false,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(24, 26, 24, 42),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Tagline and 18+ badge row
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            'A LITTLE PLAY. A LOT OF SPARK.',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.manrope(
                                              color: const Color(0xFFD4AF7A),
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
                                          child: Text(
                                            '18+',
                                            style: GoogleFonts.manrope(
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

                                    // Headline: Good vibes. (Manrope) & Grown-ups only. (Bodoni Moda)
                                    RichText(
                                      text: TextSpan(
                                        children: [
                                          TextSpan(
                                            text: 'Good vibes.\n',
                                            style: GoogleFonts.manrope(
                                              color: Colors.white,
                                              fontSize: 36,
                                              fontWeight: FontWeight.w800,
                                              height: 1.15,
                                              letterSpacing: -0.5,
                                            ),
                                          ),
                                          TextSpan(
                                            text: 'Grown-ups only.',
                                            style: GoogleFonts.bodoniModa(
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

                                    // Subtitle (with right margin so padlock never overlaps)
                                    Padding(
                                      padding: const EdgeInsets.only(right: 108),
                                      child: Text(
                                        "SinPlay is for adults aged 18 and over.\n"
                                        "Let's make sure you're in the right place.",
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

                        // 3D Padlock Sticker sitting over the curve on the right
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

                    // Cream Content Section
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Section label: BEFORE WE BEGIN
                            Text(
                              'BEFORE WE BEGIN',
                              style: GoogleFonts.manrope(
                                color: const Color(0xFF806B72),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.4,
                              ),
                            ),
                            const SizedBox(height: 4),

                            // Date of birth heading
                            Text(
                              'Date of birth',
                              style: GoogleFonts.manrope(
                                color: maroon,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 14),

                            // 3 Date Cards (DAY, MONTH, YEAR)
                            Row(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: _buildDateField(
                                    label: 'DAY',
                                    controller: dayController,
                                    focusNode: dayFocusNode,
                                    nextFocusNode: monthFocusNode,
                                    maxLength: 2,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  flex: 3,
                                  child: _buildDateField(
                                    label: 'MONTH',
                                    controller: monthController,
                                    focusNode: monthFocusNode,
                                    nextFocusNode: yearFocusNode,
                                    maxLength: 2,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  flex: 4,
                                  child: _buildDateField(
                                    label: 'YEAR',
                                    controller: yearController,
                                    focusNode: yearFocusNode,
                                    nextFocusNode: null,
                                    maxLength: 4,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 24),

                            // Privacy heading
                            Text(
                              'Your birthday stays private.\nAlways.',
                              style: GoogleFonts.manrope(
                                color: maroon,
                                fontSize: 21,
                                height: 1.25,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                              ),
                            ),

                            const SizedBox(height: 20),

                            // Checkbox 1: 18+ confirmation
                            _buildConsentRow(
                              value: isAdultConfirmed,
                              onChanged: (val) {
                                setState(() => isAdultConfirmed = val ?? false);
                              },
                              text: 'I confirm that I am 18 years or older.',
                            ),

                            const SizedBox(height: 16),

                            // Checkbox 2: Terms of Service
                            _buildConsentRow(
                              value: termsAccepted,
                              onChanged: (val) {
                                setState(() => termsAccepted = val ?? false);
                              },
                              text: 'I agree to the Terms of Service and Privacy Policy, and to play respectfully.',
                            ),

                            const Spacer(),

                            // Big Pill Button: "Confirm & continue"
                            TactileTap(
                              onTap: confirmAge,
                              child: Container(
                                height: 60,
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Color(0xFF421528),
                                      Color(0xFF280B17),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(30),
                                  boxShadow: [
                                    BoxShadow(
                                      color: maroon.withValues(alpha: 0.28),
                                      blurRadius: 18,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    const SizedBox(width: 18),
                                    Expanded(
                                      child: Text(
                                        'Confirm & continue',
                                        style: GoogleFonts.manrope(
                                          color: Colors.white,
                                          fontSize: 17,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: -0.1,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: const BoxDecoration(
                                        color: gold,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Center(
                                        child: Icon(
                                          Icons.north_east,
                                          color: maroon,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),

                            // Consent notice footer
                            Center(
                              child: Text(
                                'You can skip any challenge. Consent comes first.',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.manrope(
                                  color: const Color(0xFF8A7E72),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),

                            SizedBox(height: max(30.0, MediaQuery.of(context).padding.bottom + 16)),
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
    ),
  );
}

  Widget _buildDateField({
    required String label,
    required TextEditingController controller,
    required FocusNode focusNode,
    FocusNode? nextFocusNode,
    required int maxLength,
  }) {
    return GestureDetector(
      onTap: () => focusNode.requestFocus(),
      behavior: HitTestBehavior.opaque,
      child: Container(
        constraints: const BoxConstraints(minHeight: 58),
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFCF7),
          border: Border.all(
            color: const Color(0xFFDCC8B9),
            width: 1.0,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: GoogleFonts.manrope(
                color: const Color(0xFF806B72),
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 2),
            TextField(
              controller: controller,
              focusNode: focusNode,
              keyboardType: TextInputType.number,
              maxLength: maxLength,
              textAlignVertical: TextAlignVertical.center,
              cursorColor: maroon,
              onChanged: (val) {
                if (val.length >= maxLength) {
                  if (nextFocusNode != null) {
                    nextFocusNode.requestFocus();
                  } else {
                    focusNode.unfocus();
                  }
                }
              },
              style: GoogleFonts.manrope(
                color: maroon,
                fontSize: 22,
                height: 1.1,
                fontWeight: FontWeight.w800,
              ),
              decoration: const InputDecoration(
                isDense: true,
                filled: false,
                fillColor: Colors.transparent,
                counterText: '',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConsentRow({
    required bool value,
    required ValueChanged<bool?> onChanged,
    required String text,
  }) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      behavior: HitTestBehavior.opaque,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            margin: const EdgeInsets.only(top: 1),
            decoration: BoxDecoration(
              color: value ? maroon : Colors.transparent,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: maroon,
                width: 1.8,
              ),
            ),
            child: value
                ? const Center(
                    child: Icon(
                      Icons.check,
                      size: 15,
                      color: cream,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.manrope(
                color: maroon,
                fontSize: 13,
                height: 1.4,
                fontWeight: FontWeight.w500,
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
// PROPORTIONAL CURVED HEADER CLIPPER (Zero side borders)
// --------------------------------------------------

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
