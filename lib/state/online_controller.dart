import 'dart:async';
import 'dart:math';

import 'package:wakelock_plus/wakelock_plus.dart';

import '../data/ldr_cards.dart';
import '../models/models.dart';
import '../services/online_service.dart';
import 'card_picker.dart';
import 'game_session.dart';
import 'settings_controller.dart';

enum OnlineStatus { idle, connecting, connected, reconnecting }

/// Long distance game. The server owns turns, points and pause state;
/// this controller renders the latest snapshot and sends the player's moves.
class OnlineGameController extends GameSession {
  OnlineGameController(this._settings, {Random? random})
      : _rng = random ?? Random() {
    _picker = CardPicker(_rng);
    _svc = OnlineService(onMessage: _onMessage, onClosed: _onClosed);
  }

  final SettingsController _settings;
  final Random _rng;
  late final CardPicker _picker;
  late final OnlineService _svc;

  OnlineStatus status = OnlineStatus.idle;

  String? code;
  String? _token;
  int _you = -1;
  Json? _room;

  /// Set when the room is closed by the partner or the server forgot us.
  String? goneMessage;

  /// Last server error (e.g. "Ye room already full hai").
  String? error;

  Completer<String?>? _pending;
  bool _leaving = false;
  bool _reconnecting = false;
  int _seenLevelUp = -1;

  List<Player> _players = <Player>[];
  List<bool> _online = <bool>[];

  // ───────────────────────── Connection ─────────────────────────

  /// True while a room exists on this device (lobby or game).
  bool get active => code != null && goneMessage == null;

  Json get _limits => <String, dynamic>{
        'blocked': _settings.blockedTags.toList(),
        'maxLevel': _settings.maxLevel.index,
      };

  /// Creates a room. Returns an error message, or null on success.
  Future<String?> create(String name, int avatar) =>
      _open(<String, dynamic>{
        't': 'create',
        'name': name,
        'avatar': avatar,
        'limits': _limits,
      });

  /// Joins a room. Returns an error message, or null on success.
  Future<String?> join(String roomCode, String name, int avatar) =>
      _open(<String, dynamic>{
        't': 'join',
        'code': roomCode.trim().toUpperCase(),
        'name': name,
        'avatar': avatar,
        'limits': _limits,
      });

  Future<String?> _open(Json first) async {
    await _resetLocal();
    status = OnlineStatus.connecting;
    notifyListeners();
    try {
      await _svc.connect(_settings.serverUrl);
    } catch (_) {
      status = OnlineStatus.idle;
      notifyListeners();
      return 'Server se connect nahi ho paya. Internet ya server address check karo.';
    }
    status = OnlineStatus.connected;
    final pending = Completer<String?>();
    _pending = pending;
    _svc.send(first);
    final result = await pending.future.timeout(
      const Duration(seconds: 15),
      onTimeout: () => 'Server ne jawab nahi diya, dobara try karo.',
    );
    _pending = null;
    if (result != null) {
      await _svc.close();
      status = OnlineStatus.idle;
    } else {
      _keepAwake(true);
    }
    notifyListeners();
    return result;
  }

  Future<void> _resetLocal() async {
    await _svc.close();
    code = null;
    _token = null;
    _you = -1;
    _room = null;
    goneMessage = null;
    error = null;
    _players = <Player>[];
    _online = <bool>[];
    _seenLevelUp = -1;
    _leaving = false;
    _picker.reset();
  }

  void _onMessage(Json m) {
    switch (m['t']) {
      case 'joined':
        code = m['code'] as String?;
        _token = m['token'] as String?;
        _you = (m['you'] as num?)?.toInt() ?? -1;
        _complete(null);
        break;
      case 'state':
        _applyState(m);
        break;
      case 'error':
        final msg = (m['msg'] as String?) ?? 'Kuch gadbad hui.';
        if (_pending != null) {
          _complete(msg);
        } else {
          error = msg;
          notifyListeners();
        }
        break;
      case 'gone':
        goneMessage = (m['msg'] as String?) ?? 'Room band ho gaya.';
        _complete(goneMessage);
        _svc.close();
        status = OnlineStatus.idle;
        _keepAwake(false);
        notifyListeners();
        break;
      case 'react':
        reaction.value = null; // so the same emoji twice still notifies
        reaction.value = m['emoji'] as String?;
        break;
      default:
        break;
    }
  }

  void _complete(String? result) {
    final p = _pending;
    if (p != null && !p.isCompleted) p.complete(result);
  }

  void _applyState(Json m) {
    final room = m['room'];
    if (room is! Map<String, dynamic>) return;
    _room = room;
    _you = (m['you'] as num?)?.toInt() ?? _you;
    status = OnlineStatus.connected;

    final list = (room['players'] as List<dynamic>? ?? <dynamic>[]);
    final players = <Player>[];
    final online = <bool>[];
    for (final p in list) {
      if (p is! Map<String, dynamic>) continue;
      players.add(Player(
        name: (p['name'] as String?) ?? 'Player',
        avatarIndex: (p['avatar'] as num?)?.toInt() ?? 0,
      )
        ..points = (p['points'] as num?)?.toInt() ?? 0
        ..soulTokens = (p['soul'] as num?)?.toInt() ?? 0
        ..completed = (p['completed'] as num?)?.toInt() ?? 0
        ..declined = (p['declined'] as num?)?.toInt() ?? 0);
      online.add(p['online'] == true);
    }
    _players = players;
    _online = online;

    final lu = (room['levelUp'] as num?)?.toInt() ?? 0;
    if (_seenLevelUp < 0) {
      _seenLevelUp = lu; // do not announce old level ups after a rejoin
    } else if (lu > _seenLevelUp) {
      _seenLevelUp = lu;
      final l = unlockedLevel;
      levelUpMessage = '${l.emoji} Level badh gaya: ${l.label}';
    }
    notifyListeners();
  }

  // ───────────────────────── Reconnect ─────────────────────────

  void _onClosed() {
    if (_leaving || !active) return;
    status = OnlineStatus.reconnecting;
    notifyListeners();
    _reconnectLoop();
  }

  /// Call when the app returns to the foreground (e.g. after a Telegram call).
  void onResumed() {
    if (!active || _leaving) return;
    if (!_svc.isOpen && !_reconnecting) {
      status = OnlineStatus.reconnecting;
      notifyListeners();
      _reconnectLoop();
    }
  }

  Future<void> _reconnectLoop() async {
    if (_reconnecting) return;
    _reconnecting = true;
    var delay = 1;
    while (active && !_leaving && !_svc.isOpen) {
      try {
        await _svc.connect(_settings.serverUrl, timeout: const Duration(seconds: 20));
        _svc.send(<String, dynamic>{'t': 'rejoin', 'code': code, 'token': _token});
        break;
      } catch (_) {
        await Future<void>.delayed(Duration(seconds: delay));
        delay = min(delay * 2, 15);
      }
    }
    _reconnecting = false;
  }

  // ───────────────────────── Lobby ─────────────────────────

  bool get isHost => _you == 0;
  String get roomPhase => (_room?['phase'] as String?) ?? 'lobby';
  bool get inLobby => roomPhase == 'lobby';
  bool get bothPresent => _players.length == 2;
  List<Player> get lobbyPlayers => _players;
  bool partnerOnline() => _you >= 0 && _online.length == 2 && _online[1 - _you];

  Set<String> get blockedTags =>
      ((_room?['blocked'] as List<dynamic>?) ?? <dynamic>[]).whereType<String>().toSet();

  Level get maxLevel {
    final i = (_room?['maxLevel'] as num?)?.toInt() ?? 3;
    return Level.values[i.clamp(0, 3)];
  }

  void start() => _svc.send(<String, dynamic>{'t': 'start'});

  void pushLimits() => _svc.send(<String, dynamic>{'t': 'limits', 'limits': _limits});

  void clearError() {
    error = null;
  }

  @override
  Future<void> leave() async {
    _leaving = true;
    if (_svc.isOpen) _svc.send(<String, dynamic>{'t': 'leave'});
    await Future<void>.delayed(const Duration(milliseconds: 120));
    await _svc.close();
    code = null;
    _token = null;
    _room = null;
    _players = <Player>[];
    goneMessage = null;
    status = OnlineStatus.idle;
    _keepAwake(false);
    notifyListeners();
  }

  void _keepAwake(bool on) {
    try {
      if (on) {
        WakelockPlus.enable();
      } else {
        WakelockPlus.disable();
      }
    } catch (_) {
      // Not available (tests, unsupported platform).
    }
  }

  // ───────────────────────── GameSession ─────────────────────────

  @override
  List<Player> get players => _players;

  @override
  int get currentIndex => (_room?['turn'] as num?)?.toInt() ?? 0;

  @override
  int get turnsDone => (_room?['turnsDone'] as num?)?.toInt() ?? 0;

  @override
  GamePhase get phase {
    switch (roomPhase) {
      case 'card':
        return GamePhase.cardShown;
      case 'paused':
        return GamePhase.paused;
      case 'finished':
        return GamePhase.finished;
      default:
        return GamePhase.idle;
    }
  }

  @override
  Realm? get diceRealm {
    final v = (_room?['diceRealm'] as num?)?.toInt();
    return v == null ? null : Realm.values[v.clamp(0, Realm.values.length - 1)];
  }

  @override
  int get diceValue => (_room?['diceValue'] as num?)?.toInt() ?? 1;

  @override
  Level? get cardLevel {
    final v = (_room?['cardLevel'] as num?)?.toInt();
    return v == null ? null : Level.values[v.clamp(0, 3)];
  }

  @override
  GameCard? get card {
    final c = _room?['card'];
    if (c is! Map<String, dynamic>) return null;
    return GameCard(
      id: (c['id'] as String?) ?? 'remote',
      realm: Realm.values[((c['realm'] as num?)?.toInt() ?? 0).clamp(0, 5)],
      level: Level.values[((c['level'] as num?)?.toInt() ?? 0).clamp(0, 3)],
      text: (c['text'] as String?) ?? '',
      seconds: (c['seconds'] as num?)?.toInt(),
    );
  }

  @override
  String? levelUpMessage;

  @override
  Player get current => _players[currentIndex.clamp(0, _players.length - 1)];

  @override
  Player get partner => _players[(currentIndex + 1) % _players.length];

  @override
  bool get hasGame => _players.length == 2 && !inLobby;

  @override
  Level get unlockedLevel {
    final i = (_room?['unlocked'] as num?)?.toInt() ?? 0;
    return Level.values[i.clamp(0, 3)];
  }

  @override
  int get turnsUntilNextLevel {
    if (unlockedLevel.index >= maxLevel.index) return 0;
    return 5 - (turnsDone % 5);
  }

  @override
  String get cardText {
    final c = card;
    if (c == null || _players.length < 2) return '';
    return c.text
        .replaceAll('{partner}', partner.name)
        .replaceAll('{name}', current.name);
  }

  @override
  bool get canAct => hasGame && _you == currentIndex;

  @override
  bool get isOnline => true;

  @override
  bool get supportsLimits => false;

  @override
  int get mySeat => _you;

  @override
  bool get canResume {
    if (phase != GamePhase.paused) return true;
    return (_room?['pausedBy'] as num?)?.toInt() == _you;
  }

  @override
  String? get pausedByName {
    final i = (_room?['pausedBy'] as num?)?.toInt();
    if (i == null || i < 0 || i >= _players.length) return null;
    return _players[i].name;
  }

  @override
  String? get closedMessage => goneMessage;

  @override
  String? get statusNote {
    if (status == OnlineStatus.reconnecting || status == OnlineStatus.connecting) {
      return 'Dobara connect ho raha hai...';
    }
    if (_you >= 0 && _players.length == 2 && !partnerOnline()) {
      return '${_players[1 - _you].name} offline hai, wapas aate hi game chalega';
    }
    return null;
  }

  @override
  bool get canSwap =>
      phase == GamePhase.cardShown && canAct && current.soulTokens > 0;

  Level _levelFromDice(int v) {
    if (v <= 2) return Level.sweet;
    if (v <= 4) return Level.flirty;
    if (v == 5) return Level.spicy;
    return Level.forbidden;
  }

  @override
  void roll() {
    if (!canAct || phase != GamePhase.idle) return;
    final realm = Realm.values[_rng.nextInt(Realm.values.length)];
    final value = 1 + _rng.nextInt(6);
    final level = Level.values[min(_levelFromDice(value).index, unlockedLevel.index)];
    final picked = _picker.pick(kLdrCards, realm, level, blockedTags);
    if (picked == null) return;
    _svc.send(<String, dynamic>{
      't': 'roll',
      'realm': picked.realm.index,
      'value': value,
      'card': picked.toJson(),
    });
  }

  @override
  void accept() {
    if (canAct && phase == GamePhase.cardShown) {
      _svc.send(<String, dynamic>{'t': 'accept'});
    }
  }

  @override
  void decline() {
    if (canAct && phase == GamePhase.cardShown) {
      _svc.send(<String, dynamic>{'t': 'decline'});
    }
  }

  @override
  void swap() {
    final realm = diceRealm;
    final level = cardLevel;
    if (!canSwap || realm == null || level == null) return;
    final next = _picker.pick(kLdrCards, realm, level, blockedTags, exclude: card?.id);
    if (next == null) return;
    _svc.send(<String, dynamic>{'t': 'swap', 'card': next.toJson()});
  }

  @override
  void pause() => _svc.send(<String, dynamic>{'t': 'pause'});

  @override
  void resume() => _svc.send(<String, dynamic>{'t': 'resume'});

  @override
  void finish() => _svc.send(<String, dynamic>{'t': 'finish'});

  @override
  void clearLevelUp() {
    levelUpMessage = null;
  }

  @override
  void sendReaction(String emoji) =>
      _svc.send(<String, dynamic>{'t': 'react', 'emoji': emoji});

  @override
  void dispose() {
    _svc.close();
    super.dispose();
  }
}
