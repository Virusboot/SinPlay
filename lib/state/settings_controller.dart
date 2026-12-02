import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/models.dart';
import '../services/storage_service.dart';

/// App-wide settings: age gate, PIN lock, haptics, limits and custom cards.
class SettingsController extends ChangeNotifier {
  SettingsController(this._storage)
      : _blocked = _storage.blockedTags,
        _maxLevel = _storage.maxLevel,
        _custom = _storage.customCards,
        _haptics = _storage.haptics,
        _ageOk = _storage.ageConfirmed;

  final StorageService _storage;

  Set<String> _blocked;
  Level _maxLevel;
  List<GameCard> _custom;
  bool _haptics;
  bool _ageOk;

  /// Session flag: the PIN has been entered since the app opened.
  bool unlocked = false;

  Set<String> get blockedTags => _blocked;
  Level get maxLevel => _maxLevel;
  List<GameCard> get customCards => List<GameCard>.unmodifiable(_custom);
  bool get haptics => _haptics;
  bool get ageConfirmed => _ageOk;
  bool get hasPin => _storage.pinHash != null;

  String get serverUrl => _storage.serverUrl;

  String get player1Name =>
      _storage.name1.trim().isEmpty ? 'Aanya' : _storage.name1.trim();
  String get player2Name =>
      _storage.name2.trim().isEmpty ? 'Rohan' : _storage.name2.trim();

  Future<void> setPlayerNames(String p1, String p2) async {
    await _storage.savePlayers(
      p1.trim().isEmpty ? 'Aanya' : p1.trim(),
      p2.trim().isEmpty ? 'Rohan' : p2.trim(),
      _storage.avatar1,
      _storage.avatar2,
    );
    notifyListeners();
  }

  Future<void> setServerUrl(String url) async {
    await _storage.setServerUrl(url);
    notifyListeners();
  }

  StorageService get storage => _storage;

  Future<void> confirmAge() async {
    _ageOk = true;
    await _storage.setAgeConfirmed(true);
    notifyListeners();
  }

  Future<void> setHaptics(bool v) async {
    _haptics = v;
    await _storage.setHaptics(v);
    notifyListeners();
  }

  void tap() {
    if (_haptics) HapticFeedback.selectionClick();
  }

  void thud() {
    if (_haptics) HapticFeedback.mediumImpact();
  }

  Future<void> toggleTag(String tag) async {
    if (_blocked.contains(tag)) {
      _blocked = Set<String>.from(_blocked)..remove(tag);
    } else {
      _blocked = Set<String>.from(_blocked)..add(tag);
    }
    await _storage.setBlockedTags(_blocked);
    notifyListeners();
  }

  Future<void> setMaxLevel(Level level) async {
    _maxLevel = level;
    await _storage.setMaxLevel(level);
    notifyListeners();
  }

  Future<void> addCustomCard(GameCard card) async {
    _custom = <GameCard>[..._custom, card];
    await _storage.setCustomCards(_custom);
    notifyListeners();
  }

  Future<void> removeCustomCard(String id) async {
    _custom = _custom.where((c) => c.id != id).toList();
    await _storage.setCustomCards(_custom);
    notifyListeners();
  }

  // ── PIN lock ──────────────────────────────────────────────
  String _hash(String pin) =>
      sha256.convert(utf8.encode('sinplay::$pin')).toString();

  Future<void> setPin(String pin) async {
    await _storage.setPinHash(_hash(pin));
    unlocked = true;
    notifyListeners();
  }

  Future<void> removePin() async {
    await _storage.setPinHash(null);
    notifyListeners();
  }

  bool verifyPin(String pin) {
    final ok = _storage.pinHash == _hash(pin);
    if (ok) {
      unlocked = true;
      notifyListeners();
    }
    return ok;
  }

  void lockNow() {
    if (hasPin) {
      unlocked = false;
      notifyListeners();
    }
  }
}
