import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../state/settings_controller.dart';
import 'game_category_screen.dart';
import 'game_mode_screen.dart';
import 'truth_dare_screen.dart';

/// Screen: Game Summary Screen (Figma Exact Match)
/// - Background: Rich wine angled radial spotlight (#6B263D to #200B16)
/// - Top Bar: Gold SinPlay logo (left) & Close X icon (right)
/// - Orbit Ring & 3D Trophy sticker with glowing heart & confetti
/// - Typography:
///     "Well played," (White, 32px bold)
///     "great company." (Gold serif italic, 38px)
///     "The best part? The stories you made." (Soft beige muted, 13.5px)
/// - Stats Card (#F7EEDC cream):
///     10 TURNS | 240 POINTS | 18m PLAYED
/// - Tonight's Spark Leaderboard:
///     01 Aanya (Tonight's Spark) • 140 pts
///     02 Rohan • 100 pts
/// - CTA Pill Button: "Play Again" (Gold #E8D393) with dark circle refresh icon button
/// - Footer: "Try another game" (left) & "Back home" (right)
class GameSummaryScreen extends StatefulWidget {
  const GameSummaryScreen({
    super.key,
    this.turns = 10,
    this.totalPoints = 240,
    this.timePlayedMinutes = 18,
    this.player1Name = 'Aanya',
    this.player1Points = 140,
    this.player2Name = 'Rohan',
    this.player2Points = 100,
  });

  final int turns;
  final int totalPoints;
  final int timePlayedMinutes;
  final String player1Name;
  final int player1Points;
  final String player2Name;
  final int player2Points;

  @override
  State<GameSummaryScreen> createState() => _GameSummaryScreenState();
}

class _GameSummaryScreenState extends State<GameSummaryScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _trophyAnimController;

  @override
  void initState() {
    super.initState();
    _trophyAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
  }

  @override
  void dispose() {
    _trophyAnimController.dispose();
    super.dispose();
  }

  void _onClose() {
    final settings = context.read<SettingsController>();
    settings.tap();
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _onPlayAgain() {
    final settings = context.read<SettingsController>();
    settings.thud();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        builder: (_) => const TruthDareScreen(),
      ),
    );
  }

  void _onTryAnotherGame() {
    final settings = context.read<SettingsController>();
    settings.tap();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        builder: (_) => const GameCategoryScreen(gameMode: AppGameMode.together),
      ),
    );
  }

  void _onBackHome() {
    final settings = context.read<SettingsController>();
    settings.tap();
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF200B16),
      body: Stack(
        children: <Widget>[
          // Background: Radial Wine Glow transformed matching Figma matrix
          Positioned.fill(
            child: SizedBox.expand(
              child: ClipRect(
                child: Transform(
                  alignment: Alignment.center,
                  // ignore: deprecated_member_use
                  transform: Matrix4.identity()
                    // ignore: deprecated_member_use
                    ..translate(0.155, -0.008)
                    ..rotateZ(33.69 * pi / 180)
                    // ignore: deprecated_member_use
                    ..scale(2.121, 1.85),
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment.center,
                        radius: 0.25,
                        colors: <Color>[
                          Color(0xFF6B263D),
                          Color(0xFF200B16),
                        ],
                        stops: <double>[0.0, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Main Scrollable Content
          SafeArea(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const SizedBox(height: 18),

                    // Top Bar: Gold SinPlay Logo (left) & Close X Icon (right)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Image.asset(
                          'assets/images/gold_sinplay_logo.png',
                          width: 88,
                          height: 22,
                          fit: BoxFit.contain,
                        ),
                        GestureDetector(
                          onTap: _onClose,
                          behavior: HitTestBehavior.opaque,
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: CustomPaint(
                              size: Size(22, 22),
                              painter: _CloseIconPainter(
                                color: Color(0xFFF7EEDC),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // Victory Orbit with 3D Trophy Sticker
                    Center(
                      child: Stack(
                        alignment: Alignment.center,
                        children: <Widget>[
                          // Orbit Ring (Victory orbit.svg: 220x220, stroke #E8D393, opacity 0.23)
                          Container(
                            width: 220,
                            height: 220,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFFE8D393).withValues(alpha: 0.23),
                                width: 1.0,
                              ),
                            ),
                          ),

                          // 3D Trophy Sticker
                          Image.asset(
                            'assets/images/trophy_sticker.png',
                            width: 155,
                            height: 155,
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.high,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Headline: "Well played, great company."
                    Text(
                      'Well played,',
                      style: GoogleFonts.manrope(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                        height: 1.15,
                      ),
                    ),
                    Text(
                      'great company.',
                      style: GoogleFonts.bodoniModa(
                        color: const Color(0xFFE8D393),
                        fontSize: 38,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w400,
                        height: 1.15,
                      ),
                    ),

                    const SizedBox(height: 6),

                    // Subtitle: "The best part? The stories you made."
                    const Text(
                      'The best part? The stories you made.',
                      style: TextStyle(
                        color: Color(0xFFD4C2CB),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w400,
                      ),
                    ),

                    const SizedBox(height: 22),

                    // Stats Card (#F7EEDC Cream)
                    Container(
                      height: 78,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7EEDC),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: <Widget>[
                          // Col 1: TURNS
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Text(
                                  '${widget.turns}',
                                  style: const TextStyle(
                                    color: Color(0xFF220815),
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800,
                                    height: 1.1,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'TURNS',
                                  style: GoogleFonts.manrope(
                                    color: const Color(0xFF7A6F62),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Vertical divider
                          Container(
                            width: 1,
                            height: 38,
                            color: const Color(0xFFE5D9C8),
                          ),

                          // Col 2: POINTS
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Text(
                                  '${widget.totalPoints}',
                                  style: const TextStyle(
                                    color: Color(0xFF220815),
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800,
                                    height: 1.1,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'POINTS',
                                  style: GoogleFonts.manrope(
                                    color: const Color(0xFF7A6F62),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Vertical divider
                          Container(
                            width: 1,
                            height: 38,
                            color: const Color(0xFFE5D9C8),
                          ),

                          // Col 3: PLAYED
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Text(
                                  '${widget.timePlayedMinutes}m',
                                  style: const TextStyle(
                                    color: Color(0xFF220815),
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800,
                                    height: 1.1,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'PLAYED',
                                  style: GoogleFonts.manrope(
                                    color: const Color(0xFF7A6F62),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Tonight's Spark Ranking Card
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF2D101F),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFF4A1A2E).withValues(alpha: 0.5),
                        ),
                      ),
                      child: Column(
                        children: <Widget>[
                          // Top Ranking Card (Winner: Tonight's Spark)
                          Container(
                            padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
                            decoration: BoxDecoration(
                              color: const Color(0xFF4A1A2E),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                const Text(
                                  "TONIGHT'S SPARK",
                                  style: TextStyle(
                                    color: Color(0xFFD4AF7A),
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: <Widget>[
                                    const Text(
                                      '01',
                                      style: TextStyle(
                                        color: Color(0xFFEAD8B1),
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        widget.player1Name,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '${widget.player1Points} pts',
                                      style: const TextStyle(
                                        color: Color(0xFFEAD8B1),
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          // Second Ranking Row (Runner Up)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
                            child: Row(
                              children: <Widget>[
                                const Text(
                                  '02',
                                  style: TextStyle(
                                    color: Color(0xFF8C727E),
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    widget.player2Name,
                                    style: const TextStyle(
                                      color: Color(0xFFD4C2CB),
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${widget.player2Points} pts',
                                  style: const TextStyle(
                                    color: Color(0xFF8C727E),
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

                    // CTA Pill Button: "Play Again" with dark circular refresh button
                    GestureDetector(
                      onTap: _onPlayAgain,
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        height: 60,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8D393),
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: const Color(0xFFE8D393).withValues(alpha: 0.3),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.only(left: 24, right: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            const Text(
                              'Play Again',
                              style: TextStyle(
                                color: Color(0xFF220815),
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.2,
                              ),
                            ),
                            Container(
                              width: 44,
                              height: 44,
                              decoration: const BoxDecoration(
                                color: Color(0xFF351020),
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: CustomPaint(
                                  size: Size(20, 20),
                                  painter: _RefreshIconPainter(
                                    color: Color(0xFFE8D393),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Footer Links Row: "Try another game" (left) & "Back home" (right)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Flexible(
                            child: GestureDetector(
                              onTap: _onTryAnotherGame,
                              behavior: HitTestBehavior.opaque,
                              child: const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                                child: Text(
                                  'Try another game',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Color(0xFFD4C2CB),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Flexible(
                            child: GestureDetector(
                              onTap: _onBackHome,
                              behavior: HitTestBehavior.opaque,
                              child: const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                                child: Text(
                                  'Back home',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.end,
                                  style: TextStyle(
                                    color: Color(0xFFD4C2CB),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: max(26.0, MediaQuery.of(context).padding.bottom + 12)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Exact vector painter for Action icon-1.svg from Untitled_icon (1).zip (Close X):
/// <svg width="22" height="22" viewBox="0 0 22 22" fill="none" ...>
/// <path d="M5.5 5.5L16.5 16.5M5.5 16.5L16.5 5.5" stroke-width="1.8" .../>
class _CloseIconPainter extends CustomPainter {
  const _CloseIconPainter({required this.color});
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
      ..moveTo(5.5 * scale, 5.5 * scale)
      ..lineTo(16.5 * scale, 16.5 * scale)
      ..moveTo(5.5 * scale, 16.5 * scale)
      ..lineTo(16.5 * scale, 5.5 * scale);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CloseIconPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Exact vector painter for Action icon.svg from Untitled_icon (1).zip (Refresh Replay):
/// <svg width="22" height="22" viewBox="0 0 22 22" fill="none" ...>
/// <path d="M18.3335 5.49999V10.4538M18.3335 10.4538V11M12.8335 11H18.3335.../>
class _RefreshIconPainter extends CustomPainter {
  const _RefreshIconPainter({required this.color});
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

    // Arrow heads
    final arrowPath = Path()
      ..moveTo(18.3335 * scale, 5.49999 * scale)
      ..lineTo(18.3335 * scale, 11.0 * scale)
      ..moveTo(12.8335 * scale, 11.0 * scale)
      ..lineTo(18.3335 * scale, 11.0 * scale);

    canvas.drawPath(arrowPath, paint);

    // Continuous circular arc matching SVG data
    final arc = Path()
      ..moveTo(18.3335 * scale, 10.4538 * scale)
      ..cubicTo(
        18.2763 * scale, 8.91898 * scale,
        17.7381 * scale, 7.4356 * scale,
        16.7879 * scale, 6.21724 * scale,
      )
      ..cubicTo(
        15.7254 * scale, 4.85483 * scale,
        14.216 * scale, 3.91132 * scale,
        12.5258 * scale, 3.55307 * scale,
      )
      ..cubicTo(
        10.8356 * scale, 3.19482 * scale,
        9.07322 * scale, 3.44484 * scale,
        7.54936 * scale, 4.25903 * scale,
      )
      ..cubicTo(
        6.0255 * scale, 5.07323 * scale,
        4.83804 * scale, 6.39933 * scale,
        4.19638 * scale, 8.00349 * scale,
      )
      ..cubicTo(
        3.55472 * scale, 9.60765 * scale,
        3.50005 * scale, 11.3869 * scale,
        4.04201 * scale, 13.0274 * scale,
      )
      ..cubicTo(
        4.58398 * scale, 14.6679 * scale,
        5.68778 * scale, 16.0644 * scale,
        7.15878 * scale, 16.9706 * scale,
      )
      ..cubicTo(
        8.62977 * scale, 17.8769 * scale,
        10.3735 * scale, 18.2346 * scale,
        12.0825 * scale, 17.9808 * scale,
      )
      ..cubicTo(
        13.7915 * scale, 17.727 * scale,
        15.356 * scale, 16.8779 * scale,
        16.5001 * scale, 15.5833 * scale,
      );

    canvas.drawPath(arc, paint);
  }

  @override
  bool shouldRepaint(covariant _RefreshIconPainter oldDelegate) =>
      oldDelegate.color != color;
}
