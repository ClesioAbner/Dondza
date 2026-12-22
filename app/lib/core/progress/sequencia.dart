import 'package:flutter/foundation.dart';

import '../relogio.dart';

/// Sequência de dias seguidos a jogar (B13, X01).
///
/// Uma proteção ([freezes]) salva a sequência se falhar exatamente um dia.
@immutable
class Sequencia {
  const Sequencia({
    this.days = 0,
    this.best = 0,
    this.lastDay,
    this.freezes = 1,
    this.playedDays = const [],
  });

  factory Sequencia.fromJson(Map<String, Object?> json) => Sequencia(
    days: json['days']! as int,
    best: json['best']! as int,
    lastDay: switch (json['lastDay']) {
      final String iso => DateTime.parse(iso),
      _ => null,
    },
    freezes: json['freezes']! as int,
    playedDays: [
      for (final iso in json['playedDays']! as List<Object?>)
        DateTime.parse(iso! as String),
    ],
  );

  final int days;
  final int best;

  /// Último dia em que se completou uma lição.
  final DateTime? lastDay;
  final int freezes;

  /// Dias jogados na última semana (para a fila S T Q Q S S D do X01).
  final List<DateTime> playedDays;

  /// A sequência ainda viva em [now] (0 se já se perdeu).
  int current(DateTime now) {
    final last = lastDay;
    if (last == null) return 0;
    final gap = daysBetween(last, now);
    if (gap <= 1 || (gap == 2 && freezes > 0)) return days;
    return 0;
  }

  /// Regista uma lição completa em [now].
  Sequencia recordPlay(DateTime now) {
    final today = dayOf(now);
    final last = lastDay;
    if (last != null && daysBetween(last, today) == 0) return this;

    final gap = last == null ? null : daysBetween(last, today);
    final usesFreeze = gap == 2 && freezes > 0;
    final next = (gap == 1 || usesFreeze) ? days + 1 : 1;
    return Sequencia(
      days: next,
      best: next > best ? next : best,
      lastDay: today,
      freezes: usesFreeze ? freezes - 1 : freezes,
      playedDays: [
        for (final day in playedDays)
          if (daysBetween(day, today) < 7) day,
        today,
      ],
    );
  }

  /// Se jogou no dia [day].
  bool playedOn(DateTime day) =>
      playedDays.any((played) => daysBetween(played, day) == 0);

  Map<String, Object?> toJson() => {
    'days': days,
    'best': best,
    'lastDay': lastDay?.toIso8601String(),
    'freezes': freezes,
    'playedDays': [for (final day in playedDays) day.toIso8601String()],
  };
}
