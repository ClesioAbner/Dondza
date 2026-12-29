/// Dados de exemplo da aba Jogar e das batalhas (etapa 6), para testes e
/// capturas: os dias seguidos, o aviso do JogarOk e duelos sem esperas.
library;

import 'dart:async';
import 'dart:math';

import 'package:dondza/features/disciplinas/domain/pergunta_quiz.dart';
import 'package:dondza/features/jogar/aviso_jogar.dart';
import 'package:dondza/features/jogar/controlador_duelo.dart';
import 'package:dondza/features/jogar/data/repositorio_duelos.dart';
import 'package:dondza/features/jogar/domain/duelo.dart';
import 'package:dondza/features/progresso/domain/registo_estudo.dart';
import 'package:flutter_riverpod/misc.dart';

import 'dados_caminho.dart';
import 'quiz_png.dart';
import 'sessao.dart';

/// 7 dias seguidos até hoje: a chama «7» do PNG.
List<DiaEstudo> seteDiasSeguidos() => [
  for (var i = 6; i >= 0; i--)
    DiaEstudo(
      dia: DateTime(agoraTeste.year, agoraTeste.month, agoraTeste.day - i),
      respostas: 10,
      certas: 7,
    ),
];

/// A aba Jogar com o [registo] e o [aviso] do JogarOk.
List<Override> comJogar({
  List<DiaEstudo> registo = const [],
  String? aviso,
}) => [
  ...comRegisto(registo),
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
  bool ninguem = false,
  bool adversarioSai = false,
}) => RepositorioDuelosFalso(
  quiz: RepositorioQuizPng(),
  sorte: Random(1),
  espera: Duration.zero,
  acertoAdversario: acerto,
  ninguem: ninguem,
  adversarioSai: adversarioSai,
);

/// O encontro com a Adélia (o primeiro adversário de exemplo).
const encontroAdelia = Encontro(
  adversario: Jogador(
    id: 'ad',
    nome: 'Adélia',
    iniciais: 'AD',
    nivel: 'Iniciante',
    vitorias: 9,
  ),
  nivel: RepositorioDuelosFalso.nivel,
  vitorias: RepositorioDuelosFalso.vitorias,
);

/// O encontro com o Dondo, quando ninguém aparece.
const encontroDondo = Encontro(
  adversario: Jogador.dondo,
  nivel: RepositorioDuelosFalso.nivel,
  vitorias: RepositorioDuelosFalso.vitorias,
);

/// Abre o Encontrámos com o [encontro] dado, sem passar pela procura.
List<Override> comEncontro(Encontro encontro) => [
  encontroProvider.overrideWith(() => _EncontroFixo(encontro)),
];

class _EncontroFixo extends ControladorEncontro {
  _EncontroFixo(this._encontro);

  final Encontro _encontro;

  @override
  Encontro? build() => _encontro;
}

List<Override> comDuelos(RepositorioDuelos duelos) => [
  ...quizPng(),
  repositorioDuelosProvider.overrideWithValue(duelos),
];

/// Uma procura que nunca acaba (À procura parado na captura), perguntas
/// que nunca chegam; com [falhar], a procura falha (sem rede).
class DuelosParados implements RepositorioDuelos {
  DuelosParados({this.falhar = false});

  final bool falhar;
  var pedidos = 0;

  @override
  Future<Encontro> procurar({String? contra}) async {
    pedidos++;
    if (falhar) throw Exception('sem rede');
    return Completer<Encontro>().future;
  }

  @override
  Future<void> sair() async {}

  @override
  Future<DueloNovo?> comecar(Encontro encontro) =>
      Completer<DueloNovo?>().future;

  @override
  Future<RespostaDuelo> responder(String d, String p, int? e) =>
      Completer<RespostaDuelo>().future;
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
