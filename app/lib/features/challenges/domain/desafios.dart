import 'package:flutter/foundation.dart';

import 'batalha.dart';
import 'pessoa.dart';

/// Uma pergunta de batalha, com a curiosidade do «Sabias?» (K08).
@immutable
class PerguntaBatalha {
  const PerguntaBatalha({
    required this.text,
    required this.options,
    required this.correct,
    required this.fact,
  });

  factory PerguntaBatalha.fromJson(Map<String, Object?> json) =>
      PerguntaBatalha(
        text: json['text']! as String,
        options: (json['options']! as List<Object?>).cast(),
        correct: json['correct']! as int,
        fact: json['fact']! as String,
      );

  final String text;
  final List<String> options;

  /// Índice da opção certa.
  final int correct;
  final String fact;
}

/// Quantas ajudas há por batalha (K04).
@immutable
class Ajudas {
  const Ajudas({this.fiftyFifty = 0, this.moreTime = 0, this.skip = 0});

  factory Ajudas.fromJson(Map<String, Object?> json) => Ajudas(
    fiftyFifty: json['fiftyFifty']! as int,
    moreTime: json['moreTime']! as int,
    skip: json['skip']! as int,
  );

  final int fiftyFifty;
  final int moreTime;
  final int skip;

  Ajudas copyWith({int? fiftyFifty, int? moreTime, int? skip}) => Ajudas(
    fiftyFifty: fiftyFifty ?? this.fiftyFifty,
    moreTime: moreTime ?? this.moreTime,
    skip: skip ?? this.skip,
  );
}

/// Quem mais ajudou a turma (K06). [personId] `me` é a própria pessoa.
@immutable
class Contributo {
  const Contributo({
    required this.personId,
    required this.games,
    required this.points,
  });

  final String personId;
  final int games;
  final int points;

  bool get me => personId == 'me';
}

/// A batalha de turmas da semana (K06).
@immutable
class BatalhaTurmas {
  const BatalhaTurmas({
    required this.mine,
    required this.theirs,
    required this.ends,
    required this.theirPoints,
    required this.helpers,
  });

  factory BatalhaTurmas.fromJson(Map<String, Object?> json) => BatalhaTurmas(
    mine: json['mine']! as String,
    theirs: json['theirs']! as String,
    ends: json['ends']! as String,
    theirPoints: json['theirPoints']! as int,
    helpers: [
      for (final h
          in (json['helpers']! as List<Object?>).cast<Map<String, Object?>>())
        Contributo(
          personId: h['person']! as String,
          games: h['games']! as int,
          points: h['points']! as int,
        ),
    ],
  );

  final String mine;
  final String theirs;

  /// Ex.: «TERMINA DOMINGO».
  final String ends;
  final int theirPoints;
  final List<Contributo> helpers;

  int get myPoints => helpers.fold(0, (sum, h) => sum + h.points);
}

/// Uma notificação do H39.
@immutable
class Aviso {
  const Aviso({
    required this.day,
    required this.icon,
    required this.title,
    required this.body,
    required this.time,
    this.accent = false,
    this.unread = false,
    this.battleId,
    this.league = false,
  });

  factory Aviso.fromJson(Map<String, Object?> json) => Aviso(
    day: json['day']! as String,
    icon: json['icon']! as String,
    title: json['title']! as String,
    body: json['body']! as String,
    time: json['time']! as String,
    accent: json['accent'] as bool? ?? false,
    unread: json['unread'] as bool? ?? false,
    battleId: json['battle'] as String?,
    league: json['league'] as bool? ?? false,
  );

  /// Secção (ex.: «HOJE»).
  final String day;

  /// Nome de um `Icones`.
  final String icon;
  final String title;
  final String body;
  final String time;

  /// Ícone laranja (é a tua vez).
  final bool accent;
  final bool unread;

  /// Abre esta batalha; ou, com [league], a liga.
  final String? battleId;
  final bool league;
}

/// Tudo o que a aba Desafios mostra. Sem backend vem de
/// `assets/data/desafios.json`.
@immutable
class Desafios {
  const Desafios({
    required this.wins,
    required this.losses,
    required this.streak,
    required this.rounds,
    required this.secondsPerRound,
    required this.powerUps,
    required this.people,
    required this.radar,
    required this.opponentCorrect,
    required this.opponentSeconds,
    required this.battles,
    required this.questions,
    required this.classBattle,
    required this.dailyQuestion,
    required this.dailyXp,
    required this.notices,
  });

  factory Desafios.fromJson(Map<String, Object?> json) {
    final record = json['record']! as Map<String, Object?>;
    final play = json['opponentPlay']! as Map<String, Object?>;
    final daily = json['dailyQuestion']! as Map<String, Object?>;
    final rounds = json['rounds']! as int;
    List<Map<String, Object?>> maps(Object? raw) =>
        (raw! as List<Object?>).cast();
    return Desafios(
      wins: record['wins']! as int,
      losses: record['losses']! as int,
      streak: record['streak']! as int,
      rounds: rounds,
      secondsPerRound: json['secondsPerRound']! as int,
      powerUps: Ajudas.fromJson(json['powerUps']! as Map<String, Object?>),
      people: [for (final p in maps(json['people'])) Pessoa.fromJson(p)],
      radar: (json['radar']! as List<Object?>).cast(),
      opponentCorrect: (play['correct']! as List<Object?>).cast(),
      opponentSeconds: (play['seconds']! as List<Object?>).cast(),
      battles: [
        for (final b in maps(json['battles']))
          Batalha.fromJson(b, rounds: rounds),
      ],
      questions: {
        for (final MapEntry(:key, :value)
            in (json['questions']! as Map<String, Object?>).entries)
          key: [for (final q in maps(value)) PerguntaBatalha.fromJson(q)],
      },
      classBattle: BatalhaTurmas.fromJson(
        json['classBattle']! as Map<String, Object?>,
      ),
      dailyQuestion: daily['text']! as String,
      dailyXp: daily['xp']! as int,
      notices: [for (final n in maps(json['notices'])) Aviso.fromJson(n)],
    );
  }

  final int wins;
  final int losses;

  /// Vitórias seguidas.
  final int streak;
  final int rounds;
  final int secondsPerRound;
  final Ajudas powerUps;
  final List<Pessoa> people;

  /// Quem aparece à volta no K02, enquanto se procura (ids).
  final List<String> radar;

  /// Como joga o adversário de exemplo em cada ronda.
  final List<bool> opponentCorrect;
  final List<int> opponentSeconds;
  final List<Batalha> battles;

  /// Perguntas por tema (só há para alguns temas).
  final Map<String, List<PerguntaBatalha>> questions;
  final BatalhaTurmas classBattle;
  final String dailyQuestion;
  final int dailyXp;
  final List<Aviso> notices;

  Pessoa person(String id) => people.firstWhere((p) => p.id == id);

  Batalha? battle(String id) => battles.where((b) => b.id == id).firstOrNull;

  /// Pode-se jogar este tema numa batalha?
  bool playable(String category) => questions.containsKey(category);

  Desafios copyWith({
    int? wins,
    int? losses,
    int? streak,
    List<Batalha>? battles,
  }) {
    return Desafios(
      wins: wins ?? this.wins,
      losses: losses ?? this.losses,
      streak: streak ?? this.streak,
      rounds: rounds,
      secondsPerRound: secondsPerRound,
      powerUps: powerUps,
      people: people,
      radar: radar,
      opponentCorrect: opponentCorrect,
      opponentSeconds: opponentSeconds,
      battles: battles ?? this.battles,
      questions: questions,
      classBattle: classBattle,
      dailyQuestion: dailyQuestion,
      dailyXp: dailyXp,
      notices: notices,
    );
  }
}
