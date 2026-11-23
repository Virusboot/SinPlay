import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/share_service.dart';
import '../theme/app_theme.dart';
import 'common.dart';

/// Interactive Telegram Video Call bar & launcher for SinPlay
/// Designed specifically for Step 6: Long Distance & Unknown Player modes
class TelegramCallBanner extends StatefulWidget {
  const TelegramCallBanner({
    super.key,
    this.roomCode,
    this.compact = false,
  });

  final String? roomCode;
  final bool compact;

  @override
  State<TelegramCallBanner> createState() => _TelegramCallBannerState();
}

class _TelegramCallBannerState extends State<TelegramCallBanner> {
  final TextEditingController _usernameController = TextEditingController();

  Future<void> _launchTelegramUser(String username) async {
    final clean = username.replaceAll('@', '').trim();
    if (clean.isEmpty) {
      await ShareService.openTelegram(context);
      return;
    }
    final uri = Uri.parse('https://t.me/$clean');
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && mounted) {
        await ShareService.openTelegram(context);
      }
    } catch (_) {
      if (mounted) {
        await ShareService.openTelegram(context);
      }
    }
  }

  void _showTelegramDialog() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.panelElevated,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              border: Border(
                top: BorderSide(color: AppColors.gold, width: 1.5),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Color(0xFF229ED9),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.send_rounded, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Telegram Video Call Bridge',
                            style: AppTheme.heading(18, color: Colors.white),
                          ),
                          Text(
                            'Play SinPlay live while talking on Telegram Video Call',
                            style: AppTheme.body(12, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.cardDark,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          const Icon(Icons.picture_in_picture_alt_rounded, color: AppColors.gold, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            'Pro Tip for Couples:',
                            style: AppTheme.heading(13, color: AppColors.goldSoft),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '1. Start video call with your partner on Telegram.\n'
                        '2. Put Telegram in Picture-in-Picture (PiP) or floating window.\n'
                        '3. Switch back to SinPlay and enjoy Truth, Dare, Jenga & Roleplay together!',
                        style: AppTheme.body(12, color: Colors.white70, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _usernameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.alternate_email, color: Color(0xFF229ED9)),
                    hintText: "Partner's Telegram username (optional)",
                    hintStyle: const TextStyle(color: AppColors.textDim, fontSize: 13),
                    filled: true,
                    fillColor: AppColors.night,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.white24),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF229ED9), width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: GlowButton(
                        label: 'Open Telegram Call',
                        icon: Icons.video_call_rounded,
                        onTap: () {
                          Navigator.pop(ctx);
                          _launchTelegramUser(_usernameController.text);
                        },
                      ),
                    ),
                    if (widget.roomCode != null) ...<Widget>[
                      const SizedBox(width: 10),
                      IconButton.filled(
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.panel,
                          side: const BorderSide(color: AppColors.gold, width: 1),
                        ),
                        icon: const Icon(Icons.share_rounded, color: AppColors.goldSoft),
                        tooltip: 'Share Room Code to Telegram',
                        onPressed: () {
                          Navigator.pop(ctx);
                          ShareService.shareInvite(widget.roomCode!);
                        },
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.compact) {
      return InkWell(
        onTap: _showTelegramDialog,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF229ED9).withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF229ED9).withValues(alpha: 0.5)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.video_call_rounded, color: Color(0xFF229ED9), size: 16),
              SizedBox(width: 6),
              Text(
                'Telegram Call',
                style: TextStyle(
                  color: Color(0xFF229ED9),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GlassPanel(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderColor: AppColors.hairline,
      child: Row(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF229ED9).withValues(alpha: 0.15),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF229ED9).withValues(alpha: 0.4), width: 1.0),
            ),
            child: const Icon(
              Icons.send_rounded,
              color: Color(0xFF229ED9),
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        'Telegram call',
                        style: AppTheme.heading(13, color: AppColors.textPrimary, weight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: AppColors.panelElevated,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.hairline),
                      ),
                      child: const Text(
                        'Live',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.gold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Play live over video call with your partner',
                  style: AppTheme.body(11, color: AppColors.textMuted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GlowButton(
            label: 'Connect',
            compact: true,
            icon: Icons.video_call_rounded,
            onTap: _showTelegramDialog,
          ),
        ],
      ),
    );
  }
}
