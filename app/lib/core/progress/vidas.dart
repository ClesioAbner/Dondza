import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// Vidas (HANDOFF §2): 5 corações, cada erro custa 1 e volta 1 vida a cada
/// 30 minutos. Objeto imutável: cada operação devolve um novo valor.
@immutable
class Vidas {
  const Vidas({this.count = max, this.refillFrom});

  factory Vidas.fromJson(Map<String, Object?> json) => Vidas(
    count: json['count']! as int,
    refillFrom: switch (json['refillFrom']) {
      final String iso => DateTime.parse(iso),
      _ => null,
    },
  );

  static const max = 5;
  static const refillEvery = Duration(minutes: 30);

  final int count;

  /// Início do período de 30 min da próxima vida (`null` com vidas cheias).
  final DateTime? refillFrom;

  bool get isFull => count >= max;
  bool get isEmpty => count <= 0;

  /// Junta as vidas que já voltaram até [now].
  Vidas refreshed(DateTime now) {
    final from = refillFrom;
    if (isFull) return const Vidas();
    if (from == null) return this;
    final gained = now.difference(from).inMinutes ~/ refillEvery.inMinutes;
    if (gained <= 0) return this;
    final total = math.min(max, count + gained);
    if (total >= max) return const Vidas();
    return Vidas(count: total, refillFrom: from.add(refillEvery * gained));
  }

  /// Perde uma vida (um erro na lição).
  Vidas lose(DateTime now) {
    final current = refreshed(now);
    if (current.isEmpty) return current;
    return Vidas(
      count: current.count - 1,
      refillFrom: current.refillFrom ?? now,
    );
  }

  /// Ganha uma vida (ex.: praticar no X03).
  Vidas gain(DateTime now) {
    final current = refreshed(now);
    if (current.count + 1 >= max) return const Vidas();
    return Vidas(count: current.count + 1, refillFrom: current.refillFrom);
  }

  /// Tempo até à próxima vida, ou `null` com vidas cheias.
  Duration? untilNext(DateTime now) {
    final current = refreshed(now);
    final from = current.refillFrom;
    if (current.isFull || from == null) return null;
    return from.add(refillEvery).difference(now);
  }

  Map<String, Object?> toJson() => {
    'count': count,
    'refillFrom': refillFrom?.toIso8601String(),
  };
}
