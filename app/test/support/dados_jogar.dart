/// Dados de exemplo da aba Jogar e das batalhas (etapa 6), para testes e
/// capturas: os dias seguidos, o aviso do JogarOk e duelos sem esperas.
library;

import 'dart:async';
import 'dart:math';

import 'package:dondza/features/disciplinas/domain/pergunta_quiz.dart';
import 'package:dondza/features/disciplinas/domain/ronda.dart';
import 'package:dondza/features/jogar/controlador_duelo.dart';
import 'package:dondza/features/jogar/data/repositorio_amigos.dart';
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

/// A aba Jogar com o [registo].
List<Override> comJogar({List<DiaEstudo> registo = const []}) => [
  ...comRegisto(registo),
];

/// Duelos sem esperas, com as perguntas do PNG ([RepositorioQuizPng]).
/// O adversário acerta com a probabilidade [acerto] (1: sempre; 0: nunca)
/// e leva [esperaAdversario] a responder.
RepositorioDuelosFalso duelosTeste({
  double acerto = 0,
  bool ninguem = false,
  bool adversarioSai = false,
  Duration esperaAdversario = Duration.zero,
}) => RepositorioDuelosFalso(
  quiz: RepositorioQuizPng(),
  sorte: Random(1),
  espera: Duration.zero,
  esperaAdversario: esperaAdversario,
  acertoAdversario: acerto,
  ninguem: ninguem,
  adversarioSai: adversarioSai,
);

/// O desafio de Nelson por responder (`5-desafio-recebido`): ele já
/// jogou e espera até amanhã às 18:40.
final desafioNelson = Desafio(
  id: 'desafio-ne',
  amigo: RepositorioAmigosFalso.exemplo[1].jogador,
  frase: 'Quero jogar outra vez!',
  prazo: DateTime(
    agoraTeste.year,
    agoraTeste.month,
    agoraTeste.day + 1,
    18,
    40,
  ),
  amigoJogou: true,
);

/// O desafio mandado a Nelson, que ainda não jogou (`5-falta-o-amigo`).
final desafioANelson = Desafio(
  id: 'desafio-1',
  amigo: RepositorioDuelosFalso.adversarios[1],
  frase: 'Quero jogar outra vez!',
  prazo: DateTime(
    agoraTeste.year,
    agoraTeste.month,
    agoraTeste.day + 1,
    18,
    40,
  ),
);

/// O encontro com a Mércia (o primeiro adversário de exemplo, como no PNG).
final encontroMercia = Encontro(
  adversario: RepositorioDuelosFalso.adversarios.first,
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

  @override
  Future<void> desistir(String duelo) async {}
}

/// Uma batalha contra o Nelson (como no PNG) com as [perguntas] dadas, já
/// com [tu] contra [adversario] certas. Sem perguntas, acabada: o fim, com
/// os traços do PNG `9-ganhaste` quando os números são 7 e 5. Com um
/// [desafio] que o amigo ainda não jogou, ele não tem traços.
PartidaDuelo partidaPng({
  List<PerguntaQuiz> perguntas = const [],
  int tu = 0,
  int adversario = 0,
  int indice = 0,
  Jogador? contra,
  Desafio? desafio,
}) => PartidaDuelo(
  id: 'duelo-png',
  disciplina: 'mat',
  adversario: contra ?? RepositorioDuelosFalso.adversarios[1],
  perguntas: perguntas,
  indice: indice,
  marcasTu: marcas(tu, ordem: _ordemTu),
  marcasAdversario: desafio != null && !desafio.amigoJogou
      ? const []
      : marcas(adversario, ordem: _ordemAdversario),
  desafio: desafio,
  // Acabada: as que falhou, para «Rever as N que falhei».
  erradas: perguntas.isNotEmpty
      ? const []
      : [
          for (var i = tu; i < 10; i++)
            RespostaDada(
              pergunta: PerguntaQuiz(
                id: 'falhada-$i',
                enunciado: 'Quanto vale x em 3x + 5 = 17?',
                opcoes: const ['x = 2', 'x = 4', 'x = 6', 'x = 8'],
              ),
              correcao: const Correcao(escolhida: 0, indiceCerto: 1),
            ),
        ],
);

/// As perguntas certas de cada um no PNG `9-ganhaste`, por ordem de
/// preferência: [marcas] acende as primeiras [certas] destas.
const _ordemTu = [0, 2, 3, 5, 6, 7, 9, 1, 4, 8];
const _ordemAdversario = [1, 2, 5, 7, 8, 0, 3, 4, 6, 9];

/// 10 traços com [certas] acesos, nas posições de [ordem].
List<bool> marcas(
  int certas, {
  List<int> ordem = const [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
}) {
  final acesas = ordem.take(certas).toSet();
  return [for (var i = 0; i < 10; i++) acesas.contains(i)];
}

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
