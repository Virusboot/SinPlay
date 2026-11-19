import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Hand-offs to other apps. Telegram (or any chat app) carries the video call
/// and the invite; SinPlay carries the game.
class ShareService {
  /// Opens the Android share sheet with the room code. Pick Telegram there.
  static Future<void> shareInvite(String code) {
    return Share.share(
      '👑 SinPlay: Dark Fantasy Couples Game\n'
      'Mere saath khelo! Room code: $code\n'
      'SinPlay app kholo, Long Distance > Join with Code karo, aur ye code daalo.',
    );
  }

  /// Jumps to the Telegram app (back to your call) without closing the game.
  static Future<void> openTelegram(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    for (final url in <String>['tg://', 'https://t.me/']) {
      try {
        final ok = await launchUrl(
          Uri.parse(url),
          mode: LaunchMode.externalApplication,
        );
        if (ok) return;
      } catch (_) {
        // Try the next address.
      }
    }
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Telegram nahi khul paya. Recent apps se khud khol lo.'),
      ),
    );
  }
}
