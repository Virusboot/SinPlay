import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Clean calm dark atmosphere background
class NightBackground extends StatelessWidget {
  const NightBackground({super.key, required this.child});

  final Widget child;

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
                Color(0xFF100E14),
                AppColors.night,
                Color(0xFF0C0A10),
              ],
            ),
          ),
        ),
        child,
      ],
    );
  }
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

/// Clean button with subtle depth and 10px nested radius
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
    final borderRadius = BorderRadius.circular(widget.compact ? 8 : 10);

    final bg = widget.secondary
        ? AppColors.panelElevated
        : (enabled ? AppColors.gold : AppColors.panelElevated);

    final border = widget.secondary
        ? const BorderSide(color: AppColors.hairline, width: 1.0)
        : BorderSide(
            color: enabled ? AppColors.hairlineStrong : AppColors.hairline,
            width: 1.0,
          );

    final textColor = widget.secondary
        ? AppColors.textPrimary
        : (enabled ? AppColors.goldText : AppColors.textDim);

    final iconColor = textColor;

    return AnimatedScale(
      scale: _pressed ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOutCubic,
      child: Opacity(
        opacity: enabled ? 1 : 0.5,
        child: Container(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: borderRadius,
            border: Border.fromBorderSide(border),
            boxShadow: widget.secondary
                ? null
                : <BoxShadow>[
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: borderRadius,
              onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
              onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
              onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
              onTap: widget.onTap,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: widget.compact ? 14 : 20,
                  vertical: widget.compact ? 10 : 13,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    if (widget.icon != null) ...<Widget>[
                      Icon(
                        widget.icon,
                        size: widget.compact ? 16 : 18,
                        color: iconColor,
                      ),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(
                        widget.label,
                        textAlign: TextAlign.center,
                        style: AppTheme.heading(
                          widget.compact ? 13 : 14,
                          color: textColor,
                          weight: FontWeight.w600,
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

/// Frosted panel container with quiet hairline.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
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
    final radius = BorderRadius.circular(borderRadius ?? 14);
    final border = borderColor ?? AppColors.hairline;

    Widget content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.panel,
        borderRadius: radius,
        border: Border.all(color: border, width: 1.0),
      ),
      child: child,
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

/// Refined Image Card (Unslopped)
/// 16px radius, neutral surface, quiet hairline border, quiet badges.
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
    this.actionLabel = 'Play mode',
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
    final cardRadius = BorderRadius.circular(16);

    return AnimatedScale(
      scale: _pressed ? 0.985 : 1.0,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: cardRadius,
          border: Border.all(
            color: AppColors.hairline,
            width: 1.0,
          ),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Colors.black38,
              blurRadius: 14,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: cardRadius,
          child: Material(
            color: AppColors.cardDark,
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
                          color: AppColors.panel,
                        ),
                      ),
                    ),
                  ),

                  // 2. Cinematic Dark Vignette Overlay
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const <double>[0.0, 0.35, 0.75, 1.0],
                          colors: <Color>[
                            Colors.black.withValues(alpha: 0.35),
                            Colors.black.withValues(alpha: 0.75),
                            AppColors.night.withValues(alpha: 0.94),
                            AppColors.night,
                          ],
                        ),
                      ),
                    ),
                  ),

                  // 3. Card Content
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        // Top Header Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0x33000000),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.hairline),
                              ),
                              child: Icon(widget.icon, color: AppColors.goldSoft, size: 20),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0x22FFFFFF),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: AppColors.hairline),
                              ),
                              child: Text(
                                widget.badge,
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Title
                        Text(
                          widget.title,
                          style: AppTheme.heading(17, color: AppColors.textPrimary, weight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),

                        // Subtitle
                        Text(
                          widget.subtitle,
                          style: AppTheme.body(13, color: AppColors.textMuted),
                        ),
                        const SizedBox(height: 8),

                        // Description
                        Text(
                          widget.description,
                          style: AppTheme.body(12, color: AppColors.textDim, height: 1.45),
                        ),
                        const SizedBox(height: 14),

                        // Bottom Action Link
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: <Widget>[
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  widget.actionLabel,
                                  style: TextStyle(
                                    color: widget.isComingSoon ? AppColors.textDim : AppColors.gold,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  color: widget.isComingSoon ? AppColors.textDim : AppColors.gold,
                                  size: 14,
                                ),
                              ],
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

/// Clean status tag / pill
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.panelElevated,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 12, color: color ?? AppColors.gold),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: color ?? AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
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
