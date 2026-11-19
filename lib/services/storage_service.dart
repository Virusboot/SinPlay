import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';
import '../models/models.dart';

/// Thin wrapper over SharedPreferences. Everything stays on the device.
class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static Future<StorageService> create() async =>
      StorageService(await SharedPreferences.getInstance());

  static const _kAgeOk = 'age_ok';
  static const _kPinHash = 'pin_hash';
  static const _kHaptics = 'haptics';
  static const _kBlocked = 'blocked_tags';
  static const _kMaxLevel = 'max_level';
  static const _kCustom = 'custom_cards';
  static const _kName1 = 'name1';
  static const _kName2 = 'name2';
  static const _kAvatar1 = 'avatar1';
  static const _kAvatar2 = 'avatar2';
  static const _kServer = 'server_url';

  bool get ageConfirmed => _prefs.getBool(_kAgeOk) ?? false;
  Future<void> setAgeConfirmed(bool v) => _prefs.setBool(_kAgeOk, v);

  String? get pinHash => _prefs.getString(_kPinHash);
  Future<void> setPinHash(String? v) => v == null
      ? _prefs.remove(_kPinHash)
      : _prefs.setString(_kPinHash, v);

  bool get haptics => _prefs.getBool(_kHaptics) ?? true;
  Future<void> setHaptics(bool v) => _prefs.setBool(_kHaptics, v);

  Set<String> get blockedTags =>
      (_prefs.getStringList(_kBlocked) ?? <String>[]).toSet();
  Future<void> setBlockedTags(Set<String> v) =>
      _prefs.setStringList(_kBlocked, v.toList());

  Level get maxLevel {
    final i = _prefs.getInt(_kMaxLevel) ?? Level.forbidden.index;
    return Level.values[i.clamp(0, Level.values.length - 1)];
  }

  Future<void> setMaxLevel(Level v) => _prefs.setInt(_kMaxLevel, v.index);

  List<GameCard> get customCards {
    final raw = _prefs.getString(_kCustom);
    if (raw == null || raw.isEmpty) return <GameCard>[];
    try {
      return GameCard.decodeList(raw);
    } catch (_) {
      return <GameCard>[];
    }
  }

  Future<void> setCustomCards(List<GameCard> cards) =>
      _prefs.setString(_kCustom, GameCard.encodeList(cards));

  String get serverUrl => _prefs.getString(_kServer) ?? kDefaultServerUrl;
  Future<void> setServerUrl(String v) => _prefs.setString(_kServer, v.trim());

  String get name1 => _prefs.getString(_kName1) ?? '';
  String get name2 => _prefs.getString(_kName2) ?? '';
  int get avatar1 => _prefs.getInt(_kAvatar1) ?? 0;
  int get avatar2 => _prefs.getInt(_kAvatar2) ?? 1;

  Future<void> savePlayers(String n1, String n2, int a1, int a2) async {
    await _prefs.setString(_kName1, n1);
    await _prefs.setString(_kName2, n2);
    await _prefs.setInt(_kAvatar1, a1);
    await _prefs.setInt(_kAvatar2, a2);
  }
}
