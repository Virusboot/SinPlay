import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Dark gradient background with softly drifting violet smoke and star dust.
class NightBackground extends StatefulWidget {
  const NightBackground({super.key, required this.child});

  final Widget child;

  @override
  State<NightBackground> createState() => _NightBackgroundState();
}

class _NightBackgroundState extends State<NightBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                Color(0xFF140822),
                AppColors.night,
                Color(0xFF0F0418),
              ],
            ),
          ),
        ),
        AnimatedBuilder(
          animation: _c,
          builder: (context, _) =>
              CustomPaint(painter: _GlowPainter(_c.value)),
        ),
        widget.child,
      ],
    );
  }
}

class _GlowPainter extends CustomPainter {
  _GlowPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    void orb(Color color, double cx, double cy, double r, double phase, double maxAlpha) {
      final dx = sin((t + phase) * 2 * pi) * 28;
      final dy = cos((t + phase) * 2 * pi) * 24;
      final center = Offset(size.width * cx + dx, size.height * cy + dy);
      final paint = Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            color.withValues(alpha: maxAlpha),
            color.withValues(alpha: maxAlpha * 0.25),
            Colors.transparent,
          ],
          stops: const <double>[0.0, 0.5, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: r));
      canvas.drawCircle(center, r, paint);
    }

    orb(AppColors.violet, 0.15, 0.2, 280, 0, 0.26);
    orb(AppColors.crimson, 0.85, 0.75, 320, 0.5, 0.22);
    orb(AppColors.gold, 0.5, 0.45, 180, 0.25, 0.12);

    final star = Paint();
    final rng = Random(42);
    for (var i = 0; i < 48; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      final tw = 0.3 + 0.7 * ((sin((t * 2 * pi) + i * 0.7) + 1) / 2);
      final alpha = (0.08 + 0.3 * tw).clamp(0.0, 1.0);
      star.color = (i % 6 == 0 ? AppColors.goldSoft : Colors.white)
          .withValues(alpha: alpha);
      final radius = (0.5 + rng.nextDouble() * 1.0) * (0.8 + 0.4 * tw);
      canvas.drawCircle(Offset(x, y), radius, star);
    }
  }

  @override
  bool shouldRepaint(covariant _GlowPainter old) => old.t != t;
}

/// Official SinPlay Logo Widget
class SinPlayLogo extends StatelessWidget {
  const SinPlayLogo({super.key, this.height = 52, this.showIconOnly = false});

  final double height;
  final bool showIconOnly;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo.png',
      height: height,
      fit: BoxFit.contain,
    );
  }
}

/// SinPlay Luxury Gold Pill Button with bold micro-bounce and gold ambient glow.
class GlowButton extends StatefulWidget {
  const GlowButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.secondary = false,
    this.compact = false,
    this.badge,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool secondary;
  final bool compact;
  final String? badge;

  @override
  State<GlowButton> createState() => _GlowButtonState();
}

class _GlowButtonState extends State<GlowButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;

    final gradient = widget.secondary
        ? LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              AppColors.panelElevated.withValues(alpha: 0.9),
              AppColors.panel.withValues(alpha: 0.95),
            ],
          )
        : AppColors.sinPlayGold;

    final borderColor = widget.secondary
        ? AppColors.gold.withValues(alpha: 0.4)
        : AppColors.goldSoft.withValues(alpha: 0.9);

    final textColor = widget.secondary ? Colors.white : AppColors.goldText;
    final iconColor = widget.secondary ? AppColors.goldSoft : AppColors.goldText;

    return AnimatedScale(
      scale: _pressed ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeOutCubic,
      child: Opacity(
        opacity: enabled ? 1 : 0.45,
        child: Container(
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(widget.compact ? 20 : 30),
            border: Border.all(
              color: borderColor,
              width: widget.secondary ? 1.0 : 1.4,
            ),
            boxShadow: widget.secondary
                ? <BoxShadow>[
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : <BoxShadow>[
                    BoxShadow(
                      color: AppColors.goldDark.withValues(alpha: 0.4),
                      blurRadius: 22,
                      spreadRadius: 1,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(widget.compact ? 20 : 30),
              splashColor: AppColors.gold.withValues(alpha: 0.2),
              onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
              onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
              onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
              onTap: widget.onTap,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: widget.compact ? 18 : 28,
                  vertical: widget.compact ? 12 : 16,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    if (widget.icon != null) ...<Widget>[
                      Icon(
                        widget.icon,
                        size: widget.compact ? 18 : 20,
                        color: iconColor,
                      ),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(
                        widget.label,
                        textAlign: TextAlign.center,
                        style: AppTheme.heading(
                          widget.compact ? 13 : 15,
                          color: textColor,
                        ).copyWith(
                          letterSpacing: 0.4,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (widget.badge != null) ...<Widget>[
                      const SizedBox(width: 8),
                      PactBadge(widget.badge!),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Frosted glassmorphism container with blur and subtle gold rim.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderColor,
    this.borderRadius,
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color? borderColor;
  final double? borderRadius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius ?? 22);
    final border = borderColor ?? AppColors.gold.withValues(alpha: 0.24);

    Widget content = ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                AppColors.panelElevated.withValues(alpha: 0.78),
                AppColors.panel.withValues(alpha: 0.88),
                AppColors.nightSoft.withValues(alpha: 0.94),
              ],
            ),
            border: Border.all(color: border, width: 1.1),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: content,
        ),
      );
    }
    return content;
  }
}

/// Senior Designer Luxury Image Card (Dribbble Craft)
/// Combines background imagery, dark vignette overlay, gold rim lighting,
/// floating micro-badges, and refined typography.
class LuxuryImageCard extends StatefulWidget {
  const LuxuryImageCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.imagePath,
    required this.badge,
    required this.badgeColor,
    required this.icon,
    required this.iconColor,
    required this.onTap,
    this.actionLabel = 'Play This Mode',
    this.isComingSoon = false,
  });

  final String title;
  final String subtitle;
  final String description;
  final String imagePath;
  final String badge;
  final Color badgeColor;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;
  final String actionLabel;
  final bool isComingSoon;

  @override
  State<LuxuryImageCard> createState() => _LuxuryImageCardState();
}

class _LuxuryImageCardState extends State<LuxuryImageCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: widget.badgeColor.withValues(alpha: widget.isComingSoon ? 0.25 : 0.6),
            width: 1.4,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.6),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
            if (!widget.isComingSoon)
              BoxShadow(
                color: widget.badgeColor.withValues(alpha: 0.18),
                blurRadius: 28,
                spreadRadius: 1,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: Material(
            color: AppColors.panel,
            child: InkWell(
              onTapDown: (_) => setState(() => _pressed = true),
              onTapUp: (_) => setState(() => _pressed = false),
              onTapCancel: () => setState(() => _pressed = false),
              onTap: widget.onTap,
              child: Stack(
                children: <Widget>[
                  // 1. Background Imagery
                  Positioned.fill(
                    child: Image.asset(
                      widget.imagePath,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: <Color>[Color(0xFF280F33), Color(0xFF0F0617)],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 2. Cinematic Dark Vignette & Shading Gradient
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const <double>[0.0, 0.35, 0.75, 1.0],
                          colors: <Color>[
                            Colors.black.withValues(alpha: 0.35),
                            Colors.black.withValues(alpha: 0.70),
                            AppColors.night.withValues(alpha: 0.95),
                            AppColors.night,
                          ],
                        ),
                      ),
                    ),
                  ),

                  // 3. Card Content & Hierarchy
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        // Top Header Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.65),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: widget.iconColor.withValues(alpha: 0.5),
                                  width: 1.2,
                                ),
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: widget.iconColor.withValues(alpha: 0.3),
                                    blurRadius: 12,
                                  ),
                                ],
                              ),
                              child: Icon(widget.icon, color: widget.iconColor, size: 24),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.65),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: widget.badgeColor, width: 1.2),
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: widget.badgeColor.withValues(alpha: 0.3),
                                    blurRadius: 10,
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: widget.badgeColor,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    widget.badge,
                                    style: TextStyle(
                                      color: widget.badgeColor,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // Title
                        Text(
                          widget.title,
                          style: AppTheme.heading(20, color: Colors.white, weight: FontWeight.w800),
                        ),
                        const SizedBox(height: 3),

                        // Subtitle
                        Text(
                          widget.subtitle,
                          style: AppTheme.body(13, color: AppColors.goldSoft, weight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),

                        // Description
                        Text(
                          widget.description,
                          style: AppTheme.body(12, color: AppColors.textMuted, height: 1.45),
                        ),
                        const SizedBox(height: 18),

                        // Bottom Action Link
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                color: widget.badgeColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: widget.badgeColor.withValues(alpha: 0.5),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(
                                    widget.actionLabel,
                                    style: TextStyle(
                                      color: widget.badgeColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    color: widget.badgeColor,
                                    size: 15,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Gold status chip / pill for mood, tag, counts.
class PactBadge extends StatelessWidget {
  const PactBadge(
    this.label, {
    super.key,
    this.color,
    this.icon,
  });

  final String label;
  final Color? color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final baseColor = color ?? AppColors.gold;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: baseColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: baseColor.withValues(alpha: 0.38), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 12, color: baseColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: AppTheme.body(11, color: baseColor, weight: FontWeight.w600)
                .copyWith(letterSpacing: 0.6),
          ),
        ],
      ),
    );
  }
}

/// Feature card for primary dashboard actions.
class ModernActionCard extends StatefulWidget {
  const ModernActionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.accentColor,
    this.badge,
    this.hero = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final Color? accentColor;
  final String? badge;
  final bool hero;

  @override
  State<ModernActionCard> createState() => _ModernActionCardState();
}

class _ModernActionCardState extends State<ModernActionCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final accent = widget.accentColor ?? AppColors.gold;
    final radius = BorderRadius.circular(22);

    return AnimatedScale(
      scale: _pressed ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeOutCubic,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: widget.hero
              ? AppColors.sinPlayPurple
              : LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[
                    AppColors.panelElevated.withValues(alpha: 0.85),
                    AppColors.panel.withValues(alpha: 0.9),
                  ],
                ),
          border: Border.all(
            color: widget.hero
                ? AppColors.gold.withValues(alpha: 0.6)
                : AppColors.gold.withValues(alpha: 0.25),
            width: 1.2,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: accent.withValues(alpha: widget.hero ? 0.25 : 0.08),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: radius,
            onTapDown: (_) => setState(() => _pressed = true),
            onTapUp: (_) => setState(() => _pressed = false),
            onTapCancel: () => setState(() => _pressed = false),
            onTap: widget.onTap,
            child: Padding(
              padding: EdgeInsets.all(widget.hero ? 20 : 16),
              child: Row(
                children: <Widget>[
                  Container(
                    width: widget.hero ? 52 : 46,
                    height: widget.hero ? 52 : 46,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: widget.hero
                          ? AppColors.sinPlayGold
                          : const LinearGradient(
                              colors: <Color>[
                                AppColors.panel,
                                AppColors.nightSoft,
                              ],
                            ),
                      border: Border.all(
                        color: AppColors.gold.withValues(alpha: 0.35),
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        widget.icon,
                        color: widget.hero ? AppColors.goldText : AppColors.goldSoft,
                        size: widget.hero ? 26 : 22,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Flexible(
                              child: Text(
                                widget.title,
                                style: AppTheme.heading(
                                  widget.hero ? 17 : 15,
                                  color: Colors.white,
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (widget.badge != null) ...<Widget>[
                              const SizedBox(width: 8),
                              PactBadge(widget.badge!, color: AppColors.goldSoft),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.subtitle,
                          style: AppTheme.body(12, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.panel.withValues(alpha: 0.6),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: AppColors.goldSoft,
                      size: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Page scaffold with the dark fantasy backdrop and an optional title.
class NightScaffold extends StatelessWidget {
  const NightScaffold({
    super.key,
    required this.body,
    this.title,
    this.actions,
    this.bottom,
  });

  final Widget body;
  final String? title;
  final List<Widget>? actions;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: title == null
          ? null
          : AppBar(
              title: Text(
                title!,
                style: AppTheme.heading(18, color: AppColors.goldSoft),
              ),
              centerTitle: true,
              actions: actions,
            ),
      body: NightBackground(
        child: SafeArea(child: body),
      ),
      bottomNavigationBar: bottom,
    );
  }
}

/// Small gold section label.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10, top: 6),
        child: Text(
          text.toUpperCase(),
          style: AppTheme.body(11,
                  color: AppColors.goldSoft, weight: FontWeight.w700)
              .copyWith(letterSpacing: 1.8),
        ),
      );
}
