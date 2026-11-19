import 'dart:convert';

enum Realm { truth, dare, curse, temptation, wild, mercy }

enum Level { sweet, flirty, spicy, forbidden }

extension RealmInfo on Realm {
  String get emoji {
    switch (this) {
      case Realm.truth:
        return '💬';
      case Realm.dare:
        return '⚡';
      case Realm.curse:
        return '💀';
      case Realm.temptation:
        return '💋';
      case Realm.wild:
        return '🐾';
      case Realm.mercy:
        return '🤍';
    }
  }

  String get label {
    switch (this) {
      case Realm.truth:
        return 'Truth';
      case Realm.dare:
        return 'Dare';
      case Realm.curse:
        return 'Curse';
      case Realm.temptation:
        return 'Temptation';
      case Realm.wild:
        return 'Wild';
      case Realm.mercy:
        return 'Mercy';
    }
  }

  String get tagline {
    switch (this) {
      case Realm.truth:
        return 'Dil ki sachai';
      case Realm.dare:
        return 'Himmat dikhao';
      case Realm.curse:
        return 'Sweet penalty';
      case Realm.temptation:
        return 'Lalach ka khel';
      case Realm.wild:
        return 'Wild & uncensored';
      case Realm.mercy:
        return 'Dil ka sukoon';
    }
  }
}

extension LevelInfo on Level {
  String get label {
    switch (this) {
      case Level.sweet:
        return 'Sweet';
      case Level.flirty:
        return 'Flirty';
      case Level.spicy:
        return 'Spicy';
      case Level.forbidden:
        return 'Forbidden';
    }
  }

  String get emoji {
    switch (this) {
      case Level.sweet:
        return '🌙';
      case Level.flirty:
        return '💋';
      case Level.spicy:
        return '🔥';
      case Level.forbidden:
        return '🖤';
    }
  }

  int get points {
    switch (this) {
      case Level.sweet:
        return 10;
      case Level.flirty:
        return 15;
      case Level.spicy:
        return 20;
      case Level.forbidden:
        return 30;
    }
  }
}

/// Categories a couple can switch off ("hard limits").
class CardTags {
  static const kiss = 'kiss';
  static const touch = 'touch';
  static const blindfold = 'blindfold';
  static const roleplay = 'roleplay';
  static const fantasy = 'fantasy';
  static const whisper = 'whisper';
  static const dance = 'dance';
  static const photo = 'photo';
  static const voice = 'voice';

  static const all = <String>[
    kiss,
    touch,
    blindfold,
    roleplay,
    fantasy,
    whisper,
    dance,
    photo,
    voice,
  ];

  static String label(String tag) {
    switch (tag) {
      case kiss:
        return 'Physical Tasks';
      case touch:
        return 'Sensual Touch';
      case blindfold:
        return 'Blindfold / Senses';
      case roleplay:
        return 'Roleplay';
      case fantasy:
        return 'Fantasy / Kink';
      case whisper:
        return 'Voice Tasks';
      case dance:
        return 'Public / Outdoor';
      case photo:
        return 'Photo / Selfie';
      case voice:
        return 'Video Call';
      default:
        return tag;
    }
  }
}

class GameCard {
  const GameCard({
    required this.id,
    required this.realm,
    required this.level,
    required this.text,
    this.tags = const <String>[],
    this.seconds,
    this.isCustom = false,
  });

  final String id;
  final Realm realm;
  final Level level;

  /// Use `{partner}` for the other player's name.
  final String text;
  final List<String> tags;

  /// Optional timer hint shown on the card.
  final int? seconds;
  final bool isCustom;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'realm': realm.index,
        'level': level.index,
        'text': text,
        'tags': tags,
        'seconds': seconds,
      };

  factory GameCard.fromJson(Map<String, dynamic> json) => GameCard(
        id: json['id'] as String,
        realm: Realm.values[json['realm'] as int],
        level: Level.values[json['level'] as int],
        text: json['text'] as String,
        tags: List<String>.from(json['tags'] as List<dynamic>),
        seconds: json['seconds'] as int?,
        isCustom: true,
      );

  static String encodeList(List<GameCard> cards) =>
      jsonEncode(cards.map((c) => c.toJson()).toList());

  static List<GameCard> decodeList(String source) {
    final decoded = jsonDecode(source) as List<dynamic>;
    return decoded
        .map((e) => GameCard.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

const List<String> kAvatars = <String>['🍷', '💋', '🌙', '🔥', '🥂', '😈'];
const List<String> kAvatarNames = <String>['Charming', 'Flirty', 'Dreamy', 'Wild', 'Classy', 'Playful'];

class Player {
  Player({required this.name, required this.avatarIndex});

  String name;
  int avatarIndex;
  int points = 0;
  int soulTokens = 3;
  int completed = 0;
  int declined = 0;

  String get avatar => kAvatars[avatarIndex % kAvatars.length];
}
