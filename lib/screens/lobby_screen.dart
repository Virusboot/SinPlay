import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/share_service.dart';
import '../state/online_controller.dart';
import '../state/settings_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'game_screen.dart';

/// Waiting room: show the code, wait for the partner, host starts the game.
class LobbyScreen extends StatefulWidget {
  const LobbyScreen({super.key});

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  bool _moved = false;

  Future<void> _leave(OnlineGameController online) async {
    final nav = Navigator.of(context);
    await online.leave();
    nav.popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final online = context.watch<OnlineGameController>();
    final code = online.code ?? '------';

    // Game started by the host: both phones move to the game screen.
    if (!_moved && online.hasGame) {
      _moved = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => GameScreen(session: online),
          ),
        );
      });
    }

    // Room closed (partner left, or the server forgot it).
    if (!_moved && online.goneMessage != null) {
      _moved = true;
      final msg = online.goneMessage!;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        final nav = Navigator.of(context);
        final messenger = ScaffoldMessenger.of(context);
        await online.leave();
        nav.popUntil((r) => r.isFirst);
        messenger.showSnackBar(SnackBar(content: Text(msg)));
      });
    }

    final players = online.lobbyPlayers;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave(online);
      },
      child: NightScaffold(
        title: 'Pact Room',
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 64, 20, 24),
          children: <Widget>[
            GlassPanel(
              borderColor: AppColors.gold,
              child: Column(
                children: <Widget>[
                  Text('ROOM CODE',
                      style: AppTheme.body(11, color: AppColors.gold)
                          .copyWith(letterSpacing: 3)),
                  const SizedBox(height: 8),
                  SelectableText(
                    code,
                    style: AppTheme.heading(40, color: AppColors.goldSoft)
                        .copyWith(letterSpacing: 8),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: GlowButton(
                          label: 'Share',
                          icon: Icons.share_rounded,
                          compact: true,
                          onTap: () => ShareService.shareInvite(code),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GlowButton(
                          label: 'Copy',
                          icon: Icons.copy_rounded,
                          compact: true,
                          secondary: true,
                          onTap: () async {
                            final messenger = ScaffoldMessenger.of(context);
                            await Clipboard.setData(ClipboardData(text: code));
                            messenger.showSnackBar(
                              const SnackBar(content: Text('Room code copied to clipboard')),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  GlowButton(
                    label: 'Open Telegram',
                    icon: Icons.send_rounded,
                    compact: true,
                    secondary: true,
                    onTap: () => ShareService.openTelegram(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            GlassPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SectionLabel('Connected Partners'),
                  for (var i = 0; i < 2; i++)
                    _SeatRow(
                      player: i < players.length ? players[i] : null,
                      isYou: online.mySeat == i,
                      isHost: i == 0,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            GlassPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SectionLabel('Combined Boundaries'),
                  Text(
                    'Max level: ${online.maxLevel.emoji} ${online.maxLevel.label}\n'
                    'Blocked categories: ${online.blockedTags.isEmpty ? 'None' : online.blockedTags.map(CardTags.label).join(', ')}',
                    style: AppTheme.body(13, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Boundaries are strictly shared: whatever either player disables stays locked.',
                    style: AppTheme.body(11, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (online.isHost)
              GlowButton(
                label: online.bothPresent
                    ? 'Start Intimate Session'
                    : 'Waiting for Partner...',
                icon: Icons.nightlight_round,
                onTap: online.bothPresent
                    ? () {
                        context.read<SettingsController>().thud();
                        online.start();
                      }
                    : null,
              )
            else
              Center(
                child: Text(
                  online.bothPresent
                      ? 'Waiting for Host to start session...'
                      : 'Connecting...',
                  style: AppTheme.body(13, color: AppColors.textMuted),
                ),
              ),
            const SizedBox(height: 12),
            GlowButton(
              label: 'Leave Room',
              icon: Icons.logout_rounded,
              secondary: true,
              compact: true,
              onTap: () => _leave(online),
            ),
            if (online.statusNote != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  online.statusNote!,
                  textAlign: TextAlign.center,
                  style: AppTheme.body(12, color: AppColors.gold),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SeatRow extends StatelessWidget {
  const _SeatRow({
    required this.player,
    required this.isYou,
    required this.isHost,
  });

  final Player? player;
  final bool isYou;
  final bool isHost;

  @override
  Widget build(BuildContext context) {
    final p = player;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: <Widget>[
          Text(p?.avatar ?? '⏳', style: const TextStyle(fontSize: 26)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              p == null
                  ? 'Waiting for partner...'
                  : '${p.name}${isYou ? ' (You)' : ''}${isHost ? '  ·  Host' : ''}',
              style: AppTheme.body(15,
                  color: p == null ? AppColors.textMuted : AppColors.textPrimary),
            ),
          ),
          if (p != null)
            const Icon(Icons.circle, size: 10, color: Color(0xFF4CAF50)),
        ],
      ),
    );
  }
}
