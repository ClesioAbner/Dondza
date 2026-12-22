import 'package:flutter/foundation.dart';

/// Nível do jogador a partir do XP total (E21: «Nível 7 · 320 de 500 XP»).
/// Cada nível pede [porNivel] XP.
@immutable
class NivelXp {
  const NivelXp._(this.level, this.xpInLevel);

  factory NivelXp.of(int xp) {
    final safe = xp < 0 ? 0 : xp;
    return NivelXp._(safe ~/ porNivel + 1, safe % porNivel);
  }

  static const porNivel = 500;

  /// Começa no 1.
  final int level;

  /// XP já feito dentro do nível atual (0…[porNivel] − 1).
  final int xpInLevel;

  /// Fração da barra (0–1).
  double get fraction => xpInLevel / porNivel;
}
