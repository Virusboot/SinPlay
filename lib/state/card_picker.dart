import 'dart:math';

import '../models/models.dart';

/// Picks cards for a realm and level, honouring blocked tags and avoiding repeats.
class CardPicker {
  CardPicker([Random? random]) : _rng = random ?? Random();

  final Random _rng;
  final Set<String> _used = <String>{};

  void reset() => _used.clear();

  GameCard? pick(
    List<GameCard> pool,
    Realm realm,
    Level level,
    Set<String> blocked, {
    String? exclude,
  }) {
    bool allowed(GameCard c) => !c.tags.any(blocked.contains);

    for (var attempt = 0; attempt < 2; attempt++) {
      for (var li = level.index; li >= 0; li--) {
        final options = pool
            .where((c) =>
                c.realm == realm &&
                c.level.index == li &&
                c.id != exclude &&
                !_used.contains(c.id) &&
                allowed(c))
            .toList();
        if (options.isNotEmpty) {
          final chosen = options[_rng.nextInt(options.length)];
          _used.add(chosen.id);
          return chosen;
        }
      }
      // Everything in this realm was used: allow repeats.
      _used.removeWhere((id) => pool.any((c) => c.id == id && c.realm == realm));
    }

    final mercy = pool.where((c) => c.realm == Realm.mercy && allowed(c)).toList();
    return mercy.isEmpty ? null : mercy[_rng.nextInt(mercy.length)];
  }
}
