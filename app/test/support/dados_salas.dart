/// Dados de exemplo das salas e do Duelo de bandeiras (etapa 6, parte B),
/// para testes e capturas.
library;

import 'dart:math';

import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/features/disciplinas/domain/pergunta_quiz.dart';
import 'package:dondza/features/jogar/data/repositorio_duelos.dart';
import 'package:dondza/features/jogar/domain/jogador.dart';
import 'package:dondza/features/salas/controlador_jogo_grupo.dart';
import 'package:dondza/features/salas/data/partilha.dart';
import 'package:dondza/features/salas/data/repositorio_salas.dart';
import 'package:dondza/features/salas/domain/jogo_grupo.dart';
import 'package:dondza/features/salas/domain/sala.dart';
import 'package:flutter_riverpod/misc.dart';

import 'quiz_png.dart';

/// O código dos PNG.
const codigoPng = '482915';

const adelia = Jogador(id: 'ad', nome: 'Adélia', iniciais: 'AD');
const mario = Jogador(id: 'mk', nome: 'Mário', iniciais: 'MK');
const neusa = Jogador(id: 'ne', nome: 'Neusa', iniciais: 'NE');

/// Salas sem esperas, com as perguntas do PNG ([RepositorioQuizPng]). Por
/// omissão a sala criada tem o código do PNG e não há outras abertas;
/// [abertas] junta a sala da Adélia (para entrar com o código).
RepositorioSalasFalso salasTeste({double acerto = 0, bool abertas = false}) =>
    RepositorioSalasFalso(
      quiz: RepositorioQuizPng(),
      sorte: Random(1),
      chegada: Duration.zero,
      acerto: acerto,
      abertas: abertas ? [RepositorioSalasFalso.exemplo] : const [],
      novoCodigo: () => codigoPng,
    );

/// As salas dadas, com o quiz do PNG e uma partilha falsa.
List<Override> comSalas(RepositorioSalas salas, {Partilha? partilha}) => [
  ...quizPng(),
  repositorioSalasProvider.overrideWithValue(salas),
  partilhaProvider.overrideWithValue(partilha ?? PartilhaFalsa()),
];

/// Um jogo a quatro já em curso (ou acabado), sem passar pela sala.
List<Override> comJogoGrupo(PartidaGrupo partida) => [
  controladorJogoGrupoProvider.overrideWith(() => _JogoFixo(partida)),
];

class _JogoFixo extends ControladorJogoGrupo {
  _JogoFixo(this._partida);

  final PartidaGrupo _partida;

  @override
  PartidaGrupo? build() => _partida;
}

/// A pergunta do PNG do Duelo4.
const perguntaDuelo4 = PerguntaQuiz(
  id: 'geo-escolhe-ng',
  enunciado: 'Toca na bandeira: Nigéria',
  opcoes: ['Tanzânia', 'Jamaica', 'Espanha', 'Nigéria'],
  forma: FormaPergunta.escolherImagem,
  imagensOpcoes: ['fl_tz.svg', 'fl_jm.svg', 'fl_es.svg', 'fl_ng.svg'],
);

/// O Duelo4 do PNG: a 1.ª de 8 rondas, os quatro a zero.
PartidaGrupo duelo4Png() => PartidaGrupo(
  id: 'grupo-png',
  origem: const DueloBandeiras(),
  jogadores: [Jogador.tu, ...RepositorioDuelosFalso.adversarios],
  perguntas: List.filled(DueloBandeiras.rondas, perguntaDuelo4),
);

/// O Pódio do PNG: Português, 10 perguntas; tu em 1.º, a Adélia em 2.º e o
/// Mário em 3.º.
PartidaGrupo podioPng() => PartidaGrupo(
  id: 'grupo-png',
  origem: const JogoDaSala(codigo: codigoPng, config: ConfigSala()),
  jogadores: const [Jogador.tu, adelia, mario],
  perguntas: List.filled(
    10,
    const PerguntaQuiz(
      id: 'p',
      enunciado: '?',
      opcoes: ['a', 'b'],
      nivel: NivelTrilha.iniciante,
    ),
  ),
  indice: 10,
  pontos: const {'tu': 8, 'ad': 6, 'mk': 4},
);
