import 'package:flutter/foundation.dart';

import '../trail_level.dart';

/// Onde o convidado está na trilha: o nível e o passo atual (0 = primeira
/// lição; o último passo pode ser o troféu do teste final).
@immutable
class TrailPosition {
  const TrailPosition({this.level = TrailLevel.iniciante, this.step = 0});

  factory TrailPosition.fromJson(Map<String, Object?> json) => TrailPosition(
    level: TrailLevel.values.byName(json['level']! as String),
    step: json['step']! as int,
  );

  final TrailLevel level;
  final int step;

  /// O passo seguinte num nível com [steps] passos. Depois do último,
  /// abre o nível seguinte. O Difícil não tem seguinte: o último passo
  /// (o teste final) pode repetir-se.
  TrailPosition advance(int steps) {
    if (step + 1 < steps) return TrailPosition(level: level, step: step + 1);
    final next = level.next;
    if (next == null) return this;
    return TrailPosition(level: next);
  }

  Map<String, Object?> toJson() => {'level': level.name, 'step': step};

  @override
  bool operator ==(Object other) =>
      other is TrailPosition && other.level == level && other.step == step;

  @override
  int get hashCode => Object.hash(level, step);
}
