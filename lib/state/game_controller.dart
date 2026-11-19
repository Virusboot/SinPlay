import 'dart:math';

import '../data/cards_data.dart';
import '../models/models.dart';
import 'game_session.dart';

export 'game_session.dart' show GamePhase, GameSession;

/// Runs a single local (same room) game session.
class GameController extends GameSession {
  GameController({Random? random}) : _rng = random ?? Random();

  final Random _rng;

  static const int turnsPerLevel = 5;
  static const int maxSoulTokens = 3;

  @override
  List<Player> players = <Player>[];

  @override
  int currentIndex = 0;

  /// Number of completed turns (accepted or declined).
  @override
  int turnsDone = 0;

  @override
  GamePhase phase = GamePhase.idle;
  GamePhase _phaseBeforePause = GamePhase.idle;

  @override
  Realm? diceRealm;

  @override
  int diceValue = 1;

  @override
  Level? cardLevel;

  @override
  GameCard? card;

  /// Latest "level up" message, cleared once the UI has shown it.
  @override
  String? levelUpMessage;

  Set<String> _blocked = <String>{};
  Level _userMax = Level.forbidden;
  List<GameCard> _pool = <GameCard>[];
  final Set<String> _used = <String>{};

  @override
  Player get current => players[currentIndex];

  @override
  Player get partner => players[(currentIndex + 1) % players.length];

  @override
  bool get hasGame => players.isNotEmpty;

  /// The highest level the game has unlocked so far, limited by the couple.
  @override
  Level get unlockedLevel {
    final byTurns = (turnsDone ~/ turnsPerLevel).clamp(0, Level.values.length - 1);
    return Level.values[min(byTurns, _userMax.index)];
  }

  @override
  int get turnsUntilNextLevel {
    if (unlockedLevel.index >= _userMax.index) return 0;
    return turnsPerLevel - (turnsDone % turnsPerLevel);
  }

  void start({
    required List<Player> newPlayers,
    required Set<String> blockedTags,
    required Level maxLevel,
    required List<GameCard> customCards,
  }) {
    players = newPlayers;
    currentIndex = 0;
    turnsDone = 0;
    phase = GamePhase.idle;
    diceRealm = null;
    card = null;
    cardLevel = null;
    levelUpMessage = null;
    _blocked = blockedTags;
    _userMax = maxLevel;
    _used.clear();
    _pool = <GameCard>[...kBuiltInCards, ...customCards];
    notifyListeners();
  }

  /// Update limits mid-game (from the pause menu).
  void updateLimits({required Set<String> blockedTags, required Level maxLevel}) {
    _blocked = blockedTags;
    _userMax = maxLevel;
    notifyListeners();
  }

  /// Rolls both dice and picks the card. The UI animates the reveal.
  @override
  void roll() {
    if (phase != GamePhase.idle) return;
    diceRealm = Realm.values[_rng.nextInt(Realm.values.length)];
    diceValue = 1 + _rng.nextInt(6);

    final diceLevel = _levelFromDice(diceValue);
    cardLevel = Level.values[min(diceLevel.index, unlockedLevel.index)];
    card = _pick(diceRealm!, cardLevel!);
    phase = GamePhase.cardShown;
    notifyListeners();
  }

  Level _levelFromDice(int v) {
    if (v <= 2) return Level.sweet;
    if (v <= 4) return Level.flirty;
    if (v == 5) return Level.spicy;
    return Level.forbidden;
  }

  bool _allowed(GameCard c) {
    for (final t in c.tags) {
      if (_blocked.contains(t)) return false;
    }
    return true;
  }

  GameCard? _pick(Realm realm, Level level, {String? exclude}) {
    for (var attempt = 0; attempt < 2; attempt++) {
      for (var li = level.index; li >= 0; li--) {
        final options = _pool
            .where((c) =>
                c.realm == realm &&
                c.level.index == li &&
                c.id != exclude &&
                !_used.contains(c.id) &&
                _allowed(c))
            .toList();
        if (options.isNotEmpty) {
          final chosen = options[_rng.nextInt(options.length)];
          _used.add(chosen.id);
          return chosen;
        }
      }
      // Everything used up for this realm: allow repeats.
      _used.removeWhere((id) => id.startsWith('${realm.name}-'));
    }
    // Last resort: a gentle mercy card.
    final mercy = _pool
        .where((c) => c.realm == Realm.mercy && _allowed(c))
        .toList();
    return mercy.isEmpty ? null : mercy[_rng.nextInt(mercy.length)];
  }

  /// Text of the current card with names filled in.
  @override
  String get cardText {
    final c = card;
    if (c == null) return '';
    return c.text
        .replaceAll('{partner}', partner.name)
        .replaceAll('{name}', current.name);
  }

  /// The player did it. Gives points.
  @override
  void accept() {
    if (phase != GamePhase.cardShown || card == null) return;
    final lvl = cardLevel ?? Level.sweet;
    if (card!.realm == Realm.mercy) {
      current.points += 5;
      current.soulTokens = min(maxSoulTokens, current.soulTokens + 1);
    } else {
      current.points += lvl.points;
    }
    current.completed += 1;
    _endTurn();
  }

  /// Declining is always free, never penalised.
  @override
  void decline() {
    if (phase != GamePhase.cardShown) return;
    current.declined += 1;
    _endTurn();
  }

  @override
  bool get canSwap => phase == GamePhase.cardShown && current.soulTokens > 0;

  /// Spend a Soul Token to draw a different card from the same realm.
  @override
  void swap() {
    if (!canSwap || diceRealm == null || cardLevel == null) return;
    final next = _pick(diceRealm!, cardLevel!, exclude: card?.id);
    if (next == null) return;
    current.soulTokens -= 1;
    card = next;
    notifyListeners();
  }

  void _endTurn() {
    final before = unlockedLevel;
    turnsDone += 1;
    final after = unlockedLevel;
    if (after.index > before.index) {
      levelUpMessage = '${after.emoji} Level badh gaya: ${after.label}';
    }
    currentIndex = (currentIndex + 1) % players.length;
    diceRealm = null;
    card = null;
    cardLevel = null;
    phase = GamePhase.idle;
    notifyListeners();
  }

  @override
  void clearLevelUp() {
    levelUpMessage = null;
  }

  // ── Safe word / pause ────────────────────────────────────
  @override
  void pause() {
    if (phase == GamePhase.paused || phase == GamePhase.finished) return;
    _phaseBeforePause = phase;
    phase = GamePhase.paused;
    notifyListeners();
  }

  @override
  void resume() {
    if (phase != GamePhase.paused) return;
    phase = _phaseBeforePause;
    notifyListeners();
  }

  @override
  void finish() {
    phase = GamePhase.finished;
    notifyListeners();
  }
}
