/// Dados de exemplo da aba Jogar e das batalhas (etapa 6), para testes e
/// capturas: a lista «Hoje» do PNG e duelos sem esperas.
library;

import 'dart:async';
import 'dart:math';

import 'package:dondza/features/disciplinas/domain/pergunta_quiz.dart';
import 'package:dondza/features/jogar/controlador_atividade.dart';
import 'package:dondza/features/jogar/controlador_duelo.dart';
import 'package:dondza/features/jogar/data/repositorio_atividade.dart';
import 'package:dondza/features/jogar/data/repositorio_duelos.dart';
import 'package:dondza/features/jogar/domain/atividade.dart';
import 'package:dondza/features/jogar/domain/duelo.dart';
import 'package:dondza/features/progresso/domain/registo_estudo.dart';
import 'package:flutter_riverpod/misc.dart';

import 'dados_caminho.dart';
import 'quiz_png.dart';
import 'sessao.dart';

/// Uma hora de hoje ([testNow]).
DateTime hojeAs(int hora, int minuto) =>
    DateTime(testNow.year, testNow.month, testNow.day, hora, minuto);

/// As três linhas «Hoje» do PNG do Jogar.
List<Atividade> atividadeExemplo() => [
  Atividade.licao(
    disciplina: 'Matemática',
    exame: false,
    certas: 4,
    total: 5,
    xp: 40,
    hora: hojeAs(8, 20),
  ),
  Atividade.batalha(tu: 6, adversario: 4, hora: hojeAs(13, 10)),
  Atividade.sala(disciplina: 'Português', lugar: 2, hora: hojeAs(18, 40)),
];

/// 7 dias seguidos até hoje: a chama «7» do PNG.
List<DiaEstudo> seteDiasSeguidos() => [
  for (var i = 6; i >= 0; i--)
    DiaEstudo(
      dia: DateTime(testNow.year, testNow.month, testNow.day - i),
      respostas: 10,
      certas: 7,
    ),
];

/// A aba Jogar com a [atividade] dada, o [registo] e o [aviso] do JogarOk.
List<Override> comJogar({
  List<Atividade> atividade = const [],
  List<DiaEstudo> registo = const [],
  String? aviso,
}) => [
  ...comRegisto(registo),
  repositorioAtividadeProvider.overrideWithValue(
    RepositorioAtividadeMemoria(atividade),
  ),
  if (aviso != null) avisoJogarProvider.overrideWith(() => _AvisoFixo(aviso)),
];

class _AvisoFixo extends ControladorAvisoJogar {
  _AvisoFixo(this._texto);

  final String _texto;

  @override
  String? build() => _texto;
}

/// Duelos sem esperas, com as perguntas do PNG ([RepositorioQuizPng]).
/// O adversário acerta com a probabilidade [acerto] (1: sempre; 0: nunca).
RepositorioDuelosFalso duelosTeste({
  double acerto = 0,
  List<BatalhaPassada>? historico,
}) => RepositorioDuelosFalso(
  quiz: RepositorioQuizPng(),
  sorte: Random(1),
  espera: Duration.zero,
  acertoAdversario: acerto,
  historico: historico,
);

List<Override> comDuelos(RepositorioDuelos duelos) => [
  ...quizPng(),
  repositorioDuelosProvider.overrideWithValue(duelos),
];

/// Uma procura que nunca acaba (o Procurar parado na captura), e as
/// últimas batalhas a carregar, ou a falhar com [falhar].
class DuelosParados implements RepositorioDuelos {
  DuelosParados({this.falhar = false});

  final bool falhar;
  var pedidos = 0;

  @override
  Future<Jogador> procurar(String disciplina, {String? contra}) =>
      Completer<Jogador>().future;

  @override
  Future<DueloNovo> comecar(String disciplina, Jogador adversario) =>
      Completer<DueloNovo>().future;

  @override
  Future<RespostaDuelo> responder(String d, String p, int? e) =>
      Completer<RespostaDuelo>().future;

  @override
  Future<List<BatalhaPassada>> ultimas() async {
    pedidos++;
    if (falhar) throw Exception('sem rede');
    return Completer<List<BatalhaPassada>>().future;
  }
}

/// Uma batalha contra a Adélia com as [perguntas] dadas; sem perguntas, já
/// acabada com [tu] contra [adversario] (a VitoriaB).
PartidaDuelo partidaPng({
  List<PerguntaQuiz> perguntas = const [],
  int tu = 0,
  int adversario = 0,
}) => PartidaDuelo(
  id: 'duelo-png',
  disciplina: 'mat',
  adversario: RepositorioDuelosFalso.adversarios.first,
  perguntas: perguntas,
  pontosTu: tu,
  pontosAdversario: adversario,
);

/// Abre o Duelo ou a VitoriaB com a [partida] dada, sem passar pelo Procurar.
List<Override> comPartida(PartidaDuelo partida) => [
  controladorDueloProvider.overrideWith(() => _PartidaFixa(partida)),
];

class _PartidaFixa extends ControladorDuelo {
  _PartidaFixa(this._partida);

  final PartidaDuelo _partida;

  @override
  PartidaDuelo? build() => _partida;
}
