import 'package:flutter/foundation.dart';

import '../nivel_trilha.dart';

/// Onde o convidado está na trilha: o nível e o passo atual (0 = primeira
/// lição; o último passo pode ser o troféu do teste final).
@immutable
class PosicaoTrilha {
  const PosicaoTrilha({this.level = NivelTrilha.iniciante, this.step = 0});

  factory PosicaoTrilha.fromJson(Map<String, Object?> json) => PosicaoTrilha(
    level: NivelTrilha.values.byName(json['level']! as String),
    step: json['step']! as int,
  );

  final NivelTrilha level;
  final int step;

  /// O passo seguinte num nível com [steps] passos. Depois do último,
  /// abre o nível seguinte. O Difícil não tem seguinte: o último passo
  /// (o teste final) pode repetir-se.
  PosicaoTrilha advance(int steps) {
    if (step + 1 < steps) return PosicaoTrilha(level: level, step: step + 1);
    final next = level.next;
    if (next == null) return this;
    return PosicaoTrilha(level: next);
  }

  Map<String, Object?> toJson() => {'level': level.name, 'step': step};

  @override
  bool operator ==(Object other) =>
      other is PosicaoTrilha && other.level == level && other.step == step;

  @override
  int get hashCode => Object.hash(level, step);
}
