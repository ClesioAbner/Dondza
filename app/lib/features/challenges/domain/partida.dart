import 'package:flutter/foundation.dart';

import 'batalha.dart';
import 'desafios.dart';
import 'pessoa.dart';

/// Uma batalha a ser jogada agora (K03 → K04 → K08 → K05).
///
/// Por turnos, o adversário já jogou: as respostas dele ([theirs]) são
/// conhecidas desde o início e só contam nas rondas que tu já jogaste.
/// Uma ronda saltada (ajuda «Saltar») fica `null` em [mine] e não conta
/// para nenhum dos dois.
@immutable
class Partida {
  const Partida({
    required this.opponent,
    required this.category,
    required this.questions,
    required this.theirs,
    required this.theirSeconds,
    required this.secondsPerRound,
    required this.powerUps,
    this.battleId,
    this.mine = const [],
    this.myChoices = const [],
    this.mySeconds = const [],
    this.removed = const {},
    this.extraSeconds = 0,
    this.recorded = false,
  });

  /// Começa uma batalha contra [opponent]. Se [battle] for uma batalha por
  /// turnos a meio (K01 «Jogar»), continua das rondas que já tem.
  factory Partida.start(
    Desafios data, {
    required Pessoa opponent,
    required String category,
    Batalha? battle,
  }) {
    final playable = data.playable(category)
        ? category
        : data.questions.keys.first;
    final questions = data.questions[playable]!.take(data.rounds).toList();
    final known = battle?.theirs ?? const <bool?>[];
    final mine = battle?.mine ?? const <bool?>[];
    return Partida(
      opponent: opponent,
      category: playable,
      questions: questions,
      theirs: [
        for (var i = 0; i < questions.length; i++)
          i < known.length ? known[i] ?? false : data.opponentCorrect[i],
      ],
      theirSeconds: data.opponentSeconds,
      secondsPerRound: data.secondsPerRound,
      powerUps: data.powerUps,
      battleId: battle?.id,
      mine: mine,
      // As rondas já jogadas: a escolha certa, ou a primeira errada.
      myChoices: [
        for (final (i, right) in mine.indexed)
          if (right == null) null else _choice(questions[i], right),
      ],
      mySeconds: [for (final _ in mine) 0],
    );
  }

  final Pessoa opponent;

  /// Id do tema.
  final String category;
  final List<PerguntaBatalha> questions;
  final List<bool> theirs;
  final List<int> theirSeconds;
  final int secondsPerRound;
  final Ajudas powerUps;

  /// A batalha da lista do K01, se veio de lá.
  final String? battleId;

  /// Tu, ronda a ronda: acertaste, erraste ou saltaste (`null`).
  final List<bool?> mine;
  final List<int?> myChoices;
  final List<int> mySeconds;

  /// Opções tiradas pelo 50:50 na ronda atual.
  final Set<int> removed;

  /// Segundos a mais (+10 s) na ronda atual.
  final int extraSeconds;

  /// O resultado já foi guardado (no K05).
  final bool recorded;

  int get rounds => questions.length;

  /// Rondas jogadas (e índice da ronda atual).
  int get played => mine.length;
  bool get finished => played >= rounds;
  bool get lastRound => played == rounds - 1;

  /// A pergunta da ronda atual.
  PerguntaBatalha get question => questions[played.clamp(0, rounds - 1)];

  /// Tempo da ronda atual.
  int get roundSeconds => secondsPerRound + extraSeconds;

  int get myScore => mine.where((a) => a ?? false).length;
  int get theirScore => [
    for (final (i, a) in mine.indexed)
      if (a != null && theirs[i]) i,
  ].length;

  bool get won => myScore > theirScore;
  bool get lost => myScore < theirScore;

  /// Respostas erradas (o «Rever as 2 que erraste» do K05).
  int get mistakes => mine.where((a) => a == false).length;

  /// XP ganho no fim: 60 por vitória, 20 pelo esforço.
  int get xp => won ? 60 : 20;

  /// A opção que o adversário escolheu na ronda [i].
  int theirChoice(int i) => _choice(questions[i], theirs[i]);

  static int _choice(PerguntaBatalha q, bool right) => right
      ? q.correct
      : List.generate(
          q.options.length,
          (i) => i,
        ).firstWhere((i) => i != q.correct);

  /// Responde à ronda atual; [choice] `null` é tempo esgotado.
  Partida answer(int? choice, int seconds) => _next(
    mine: choice != null && choice == question.correct,
    choice: choice,
    seconds: seconds,
  );

  /// Ajuda «Saltar»: a ronda não conta.
  Partida skip() => _next(
    mine: null,
    choice: null,
    seconds: 0,
    powerUps: powerUps.copyWith(skip: powerUps.skip - 1),
  );

  /// Ajuda «50:50»: tira duas opções erradas.
  Partida fiftyFifty() {
    final wrong = [
      for (var i = 0; i < question.options.length; i++)
        if (i != question.correct) i,
    ];
    return _copy(
      removed: wrong.take(2).toSet(),
      powerUps: powerUps.copyWith(fiftyFifty: powerUps.fiftyFifty - 1),
    );
  }

  /// Ajuda «+10 s».
  Partida moreTime() => _copy(
    extraSeconds: extraSeconds + 10,
    powerUps: powerUps.copyWith(moreTime: powerUps.moreTime - 1),
  );

  Partida markRecorded() => _copy(recorded: true);

  /// A batalha da lista, terminada, para o K01.
  Batalha toBattle(String id) => Batalha(
    id: id,
    opponentId: opponent.id,
    category: category,
    rounds: rounds,
    mine: mine,
    theirs: theirs,
    finished: true,
  );

  Partida _next({
    required bool? mine,
    required int? choice,
    required int seconds,
    Ajudas? powerUps,
  }) {
    if (finished) return this;
    return _copy(
      mine: [...this.mine, mine],
      myChoices: [...myChoices, choice],
      mySeconds: [...mySeconds, seconds],
      removed: const {},
      extraSeconds: 0,
      powerUps: powerUps,
    );
  }

  Partida _copy({
    List<bool?>? mine,
    List<int?>? myChoices,
    List<int>? mySeconds,
    Set<int>? removed,
    int? extraSeconds,
    Ajudas? powerUps,
    bool? recorded,
  }) {
    return Partida(
      opponent: opponent,
      category: category,
      questions: questions,
      theirs: theirs,
      theirSeconds: theirSeconds,
      secondsPerRound: secondsPerRound,
      powerUps: powerUps ?? this.powerUps,
      battleId: battleId,
      mine: mine ?? this.mine,
      myChoices: myChoices ?? this.myChoices,
      mySeconds: mySeconds ?? this.mySeconds,
      removed: removed ?? this.removed,
      extraSeconds: extraSeconds ?? this.extraSeconds,
      recorded: recorded ?? this.recorded,
    );
  }
}
