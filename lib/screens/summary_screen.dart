import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/ads_service.dart';
import '../state/game_session.dart';
import 'game_summary_screen.dart';

class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key, required this.session});

  final GameSession session;

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AdsService.instance.maybeShowInterstitial();
    });
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.session;
    final players = List<Player>.from(game.players)
      ..sort((a, b) => b.points.compareTo(a.points));
    final totalPoints = players.fold<int>(0, (sum, p) => sum + p.points);

    final p1 = players.isNotEmpty
        ? players[0]
        : (Player(name: 'Aanya', avatarIndex: 0)..points = 140);
    final p2 = players.length > 1
        ? players[1]
        : (Player(name: 'Rohan', avatarIndex: 1)..points = 100);

    return GameSummaryScreen(
      turns: game.turnsDone > 0 ? game.turnsDone : 10,
      totalPoints: totalPoints > 0 ? totalPoints : 240,
      timePlayedMinutes: 18,
      player1Name: p1.name,
      player1Points: p1.points > 0 ? p1.points : 140,
      player2Name: p2.name,
      player2Points: p2.points > 0 ? p2.points : 100,
    );
  }
}
