import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sinplay/data/cards_data.dart';
import 'package:sinplay/data/ldr_cards.dart';
import 'package:sinplay/models/models.dart';
import 'package:sinplay/state/card_picker.dart';
import 'package:sinplay/state/game_controller.dart';

GameController _newGame({
  Set<String> blocked = const <String>{},
  Level max = Level.forbidden,
  int seed = 1,
}) {
  final g = GameController(random: Random(seed));
  g.start(
    newPlayers: <Player>[
      Player(name: 'Aarav', avatarIndex: 0),
      Player(name: 'Isha', avatarIndex: 1),
    ],
    blockedTags: blocked,
    maxLevel: max,
    customCards: const <GameCard>[],
  );
  return g;
}

void main() {
  test('card ids are unique', () {
    final ids = kBuiltInCards.map((c) => c.id).toSet();
    expect(ids.length, kBuiltInCards.length);
  });

  test('every realm and level has at least one card', () {
    for (final r in Realm.values) {
      if (r == Realm.mercy) continue;
      for (final l in Level.values) {
        expect(
          kBuiltInCards.any((c) => c.realm == r && c.level == l),
          isTrue,
          reason: '${r.name}/${l.name} empty',
        );
      }
    }
  });

  test('turns alternate and points are awarded on accept only', () {
    final g = _newGame();
    g.roll();
    expect(g.phase, GamePhase.cardShown);
    final first = g.current;
    g.accept();
    expect(first.completed, 1);
    expect(g.current, isNot(first));

    g.roll();
    final second = g.current;
    g.decline();
    expect(second.points, 0);
    expect(second.declined, 1);
  });

  test('blocked tags never appear', () {
    final g = _newGame(blocked: CardTags.all.toSet(), seed: 3);
    for (var i = 0; i < 60; i++) {
      g.roll();
      final c = g.card;
      if (c != null) {
        expect(c.tags.isEmpty, isTrue, reason: c.id);
      }
      g.decline();
    }
  });

  test('level never exceeds the chosen maximum', () {
    final g = _newGame(max: Level.flirty, seed: 5);
    for (var i = 0; i < 40; i++) {
      g.roll();
      expect(g.cardLevel!.index <= Level.flirty.index, isTrue);
      g.decline();
    }
  });

  test('level unlocks every 5 turns', () {
    final g = _newGame();
    expect(g.unlockedLevel, Level.sweet);
    for (var i = 0; i < 5; i++) {
      g.roll();
      g.decline();
    }
    expect(g.unlockedLevel, Level.flirty);
  });

  test('pause blocks rolling and resume restores the phase', () {
    final g = _newGame();
    g.pause();
    g.roll();
    expect(g.phase, GamePhase.paused);
    g.resume();
    expect(g.phase, GamePhase.idle);
  });

  test('swap spends a soul token', () {
    final g = _newGame();
    g.roll();
    final before = g.current.soulTokens;
    g.swap();
    expect(g.current.soulTokens, before - 1);
  });

  test('partner name is filled in', () {
    final g = _newGame();
    for (var i = 0; i < 30; i++) {
      g.roll();
      expect(g.cardText.contains('{partner}'), isFalse);
      g.decline();
    }
  });

  group('long distance cards', () {
    test('ids are unique and do not clash with local cards', () {
      final ids = kLdrCards.map((c) => c.id).toList();
      expect(ids.toSet().length, ids.length);
      expect(ids.toSet().intersection(kBuiltInCards.map((c) => c.id).toSet()), isEmpty);
    });

    test('nothing needs physical touch', () {
      for (final c in kLdrCards) {
        expect(c.tags.contains(CardTags.touch), isFalse, reason: c.id);
        expect(c.tags.contains(CardTags.kiss), isFalse, reason: c.id);
      }
    });

    test('every realm and level has a card', () {
      for (final r in Realm.values) {
        if (r == Realm.mercy) continue;
        for (final l in Level.values) {
          expect(
            kLdrCards.any((c) => c.realm == r && c.level == l),
            isTrue,
            reason: '${r.name}/${l.name} empty',
          );
        }
      }
    });

    test('picker respects blocked tags and level', () {
      final picker = CardPicker(Random(2));
      final blocked = <String>{CardTags.voice, CardTags.photo};
      for (var i = 0; i < 80; i++) {
        final c = picker.pick(kLdrCards, Realm.dare, Level.flirty, blocked);
        expect(c, isNotNull);
        expect(c!.tags.any(blocked.contains), isFalse, reason: c.id);
        expect(c.level.index <= Level.flirty.index, isTrue, reason: c.id);
      }
    });
  });
}
