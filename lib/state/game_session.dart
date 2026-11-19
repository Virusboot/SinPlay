import 'package:flutter/foundation.dart';

import '../models/models.dart';

enum GamePhase { idle, cardShown, paused, finished }

/// What the game screens need. Implemented by the local (same room)
/// [GameController] and the [OnlineGameController] (long distance).
abstract class GameSession extends ChangeNotifier {
  List<Player> get players;
  int get currentIndex;
  int get turnsDone;
  GamePhase get phase;
  Realm? get diceRealm;
  int get diceValue;
  Level? get cardLevel;
  GameCard? get card;
  String? get levelUpMessage;

  Player get current;
  Player get partner;
  bool get hasGame;
  Level get unlockedLevel;
  int get turnsUntilNextLevel;
  String get cardText;
  bool get canSwap;

  void roll();
  void accept();
  void decline();
  void swap();
  void pause();
  void resume();
  void finish();
  void clearLevelUp();

  // ── Defaults for local play, overridden online ───────────────
  /// Can this device act right now (roll, accept, skip)?
  bool get canAct => true;
  bool get isOnline => false;

  /// Hard limits can be edited mid-game only on a single phone.
  bool get supportsLimits => true;

  /// Which player this device belongs to (-1 when both share a phone).
  int get mySeat => -1;

  /// Only the player who paused may resume (safe word is respected).
  bool get canResume => true;
  String? get pausedByName => null;

  /// Short note such as "Isha offline hai" or "Reconnecting...".
  String? get statusNote => null;

  /// Set when the room was closed (partner left or the server forgot it).
  String? get closedMessage => null;

  void sendReaction(String emoji) {}

  /// Latest emoji reaction from the partner (online only).
  final ValueNotifier<String?> reaction = ValueNotifier<String?>(null);

  Future<void> leave() async {}
}
