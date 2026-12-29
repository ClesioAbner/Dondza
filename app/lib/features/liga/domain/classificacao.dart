import 'package:flutter/foundation.dart';

/// Que classificação se vê na Liga.
enum Ambito {
  liga('Liga'),
  turma('Turma'),
  escola('Escola');

  const Ambito(this.label);

  final String label;
}

/// Uma linha de uma classificação (pessoa ou, na escola, turma).
@immutable
class Lugar {
  const Lugar({
    required this.name,
    required this.points,
    this.photo,
    this.me = false,
  });

  factory Lugar.fromJson(Map<String, Object?> json) => Lugar(
    name: json['name']! as String,
    points: json['points']! as int,
    photo: json['photo'] as String?,
    me: json['me'] as bool? ?? false,
  );

  final String name;
  final int points;

  /// Foto de exemplo (`assets/img/<photo>.jpg`); `null` mostra a inicial.
  final String? photo;

  /// É a própria pessoa (ou a turma dela).
  final bool me;

  /// Nome na lista da Liga: a própria pessoa leva «(tu)».
  String get label => me ? '$name (tu)' : name;

  Lugar copyWith({String? name, String? photo}) => Lugar(
    name: name ?? this.name,
    points: points,
    photo: photo ?? this.photo,
    me: me,
  );
}

/// A liga da semana e as três classificações (liga, turma e escola).
/// Sem backend vem de `assets/data/liga.json`.
@immutable
class Liga {
  const Liga({
    required this.league,
    required this.nextLeague,
    required this.endsInDays,
    required this.promoted,
    required this.className,
    required this.rankings,
  });

  factory Liga.fromJson(Map<String, Object?> json) {
    final rankings = json['rankings']! as Map<String, Object?>;
    return Liga(
      league: json['league']! as String,
      nextLeague: json['nextLeague']! as String,
      endsInDays: json['endsInDays']! as int,
      promoted: json['promoted']! as int,
      className: json['className']! as String,
      rankings: {
        for (final scope in Ambito.values)
          scope: [
            for (final item in rankings[scope.name]! as List<Object?>)
              Lugar.fromJson(item! as Map<String, Object?>),
          ]..sort((a, b) => b.points.compareTo(a.points)),
      },
    );
  }

  /// Ex.: «Liga Ouro».
  final String league;

  /// A liga para onde sobem os primeiros (ex.: «Diamante»).
  final String nextLeague;
  final int endsInDays;

  /// Quantos sobem no fim da semana.
  final int promoted;

  /// A turma da pessoa (ex.: «10.ª B»).
  final String className;

  /// Cada classificação, já ordenada do primeiro para o último.
  final Map<Ambito, List<Lugar>> rankings;

  /// «Termina em 3 dias. Os 5 primeiros sobem para Diamante.»
  String get summary {
    final days = switch (endsInDays) {
      0 => 'Termina hoje',
      1 => 'Termina amanhã',
      final n => 'Termina em $n dias',
    };
    return '$days. Os $promoted primeiros sobem para $nextLeague.';
  }
}
