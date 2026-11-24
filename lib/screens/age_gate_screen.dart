import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../state/settings_controller.dart';

/// Screen 3: Age Verification Screen (Figma Exact Match)
/// - Background: #F7EEDC (Cream)
/// - Top wave section: Dark wine gradient (#381022 to #220815)
/// - Padlock 3D heart graphic overlapping the wave
/// - Date of birth cards (Day: 24, Month: 06, Year: 2000)
/// - Checkboxes with custom SVG checkmarks
/// - Pill button: "Confirm & continue" with SVG diagonal arrow
class AgeGateScreen extends StatefulWidget {
  const AgeGateScreen({super.key, required this.onPassed});

  final VoidCallback onPassed;

  @override
  State<AgeGateScreen> createState() => _AgeGateScreenState();
}

class _AgeGateScreenState extends State<AgeGateScreen> {
  DateTime _selectedDate = DateTime(2000, 6, 24);
  bool _is18OrOlder = true;
  bool _agreedToTerms = true;

  bool get _canContinue => _is18OrOlder && _agreedToTerms;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final eighteenYearsAgo = DateTime(now.year - 18, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1930),
      lastDate: eighteenYearsAgo,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF2E0C1B),
              onPrimary: Color(0xFFF7EEDC),
              surface: Color(0xFFF7EEDC),
              onSurface: Color(0xFF2E0C1B),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.read<SettingsController>();
    final dayStr = _selectedDate.day.toString().padLeft(2, '0');
    final monthStr = _selectedDate.month.toString().padLeft(2, '0');
    final yearStr = _selectedDate.year.toString();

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
                    // Top Curved Wave Background + Padlock 3D Sticker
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

                            // Headline: "Good vibes.\nGrown-ups only."
                            RichText(
                              text: TextSpan(
                                children: <TextSpan>[
                                  const TextSpan(
                                    text: 'Good vibes.\n',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 34,
                                      fontWeight: FontWeight.w800,
                                      height: 1.15,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  TextSpan(
                                    text: 'Grown-ups only.',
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
                              'SinPlay is for adults aged 18 and over.\nLet’s make sure you’re in the right place.',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 13,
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

                // 3D Padlock Sticker sitting over the curve on the right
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

            // Body Content (Cream Section)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // Date of birth section
                  const Text(
                    'BEFORE WE BEGIN',
                    style: TextStyle(
                      color: Color(0xFF7A6F62),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.6,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Date of birth',
                    style: TextStyle(
                      color: Color(0xFF220815),
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 3 Date Input Cards
                  GestureDetector(
                    onTap: _pickDate,
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          flex: 10,
                          child: _buildDateCard('DAY', dayStr),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 10,
                          child: _buildDateCard('MONTH', monthStr),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 12,
                          child: _buildDateCard('YEAR', yearStr),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Privacy Assurance
                  const Text(
                    'Your birthday stays private.\nAlways.',
                    style: TextStyle(
                      color: Color(0xFF220815),
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Checkbox 1
                  _buildCheckboxRow(
                    checked: _is18OrOlder,
                    text: 'I confirm that I am 18 years or older.',
                    onTap: () {
                      settings.tap();
                      setState(() => _is18OrOlder = !_is18OrOlder);
                    },
                  ),

                  const SizedBox(height: 16),

                  // Checkbox 2
                  _buildCheckboxRow(
                    checked: _agreedToTerms,
                    text:
                        'I agree to the Terms of Service and\nPrivacy Policy, and to play respectfully.',
                    onTap: () {
                      settings.tap();
                      setState(() => _agreedToTerms = !_agreedToTerms);
                    },
                  ),

                  const SizedBox(height: 24),

                  // Confirm & Continue Pill Button
                  GestureDetector(
                    onTap: _canContinue
                        ? () async {
                            settings.thud();
                            await settings.confirmAge();
                            widget.onPassed();
                          }
                        : null,
                    behavior: HitTestBehavior.opaque,
                    child: Opacity(
                      opacity: _canContinue ? 1.0 : 0.5,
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
                                'Confirm & continue',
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
                  ),

                  const SizedBox(height: 14),

                  // Consent Notice
                  const Center(
                    child: Text(
                      'You can skip any challenge. Consent comes first.',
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
          ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDateCard(String label, String value) {
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFCF6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE8DFD0),
          width: 1.0,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF8A7E72),
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF220815),
              fontSize: 22,
              fontWeight: FontWeight.w700,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckboxRow({
    required bool checked,
    required String text,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: checked ? const Color(0xFF2E0C1B) : Colors.transparent,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: const Color(0xFF2E0C1B),
                width: 1.8,
              ),
            ),
            child: checked
                ? const Center(
                    child: CustomPaint(
                      size: Size(15, 15),
                      painter: _CheckmarkPainter(
                        color: Color(0xFFF7EEDC),
                      ),
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Color(0xFF220815),
                fontSize: 13.5,
                height: 1.35,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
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

/// Exact vector painter for Navigation icon-1.svg (Checkmark):
/// <svg width="17" height="17" viewBox="0 0 17 17" fill="none" ...>
/// <path d="M4.25 8.50002L7.08333 11.3334L12.75 5.66669" stroke-width="1.8" .../>
class _CheckmarkPainter extends CustomPainter {
  const _CheckmarkPainter({required this.color});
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
      ..moveTo(4.25 * scale, 8.5 * scale)
      ..lineTo(7.08333 * scale, 11.3334 * scale)
      ..lineTo(12.75 * scale, 5.66669 * scale);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CheckmarkPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Exact vector painter for Navigation icon.svg (Diagonal Arrow):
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
