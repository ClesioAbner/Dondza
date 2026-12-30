/// Dados de exemplo das salas e do Duelo de bandeiras (etapa 6, parte B),
/// para testes e capturas.
library;

import 'dart:math';

import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/core/partilha.dart';
import 'package:dondza/features/disciplinas/domain/pergunta_quiz.dart';
import 'package:dondza/features/jogar/domain/jogador.dart';
import 'package:dondza/features/salas/controlador_cultura.dart';
import 'package:dondza/features/salas/controlador_jogo_grupo.dart';
import 'package:dondza/features/salas/data/repositorio_bandeiras.dart';
import 'package:dondza/features/salas/data/repositorio_salas.dart';
import 'package:dondza/features/salas/domain/cultura.dart';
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
      bandeiras: RepositorioBandeirasLocal(
        sorte: Random(1),
        ordem: ordemBandeiras,
      ),
    );

/// Os países do Duelo de bandeiras nos testes: o Quénia (com a pergunta de
/// cultura), Moçambique (só a de cultura), o Brasil (com ela), e cinco sem
/// ela.
const ordemBandeiras = ['ke', 'mz', 'br', 'ao', 'zm', 'mw', 'gh', 'na'];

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
  id: 'bandeira-ke',
  enunciado: 'De que país é?',
  opcoes: ['Malawi', 'Quénia', 'Gana', 'Zâmbia'],
  forma: FormaPergunta.imagem,
  imagem: 'fl_ke.svg',
);

/// A pergunta de cultura do PNG (`2-cultura`).
const culturaPng = PerguntaQuiz(
  id: 'cultura-ke',
  enunciado: 'Em Nairobi dizem-te «Jambo!». O que quer dizer?',
  opcoes: ['Obrigado', 'Olá', 'Adeus', 'Desculpa'],
  forma: FormaPergunta.fotografia,
  imagem: 'lugares/pais_ke.jpg',
  credito: 'Magnific, foto 13785214',
  cultura: (codigo: 'ke', nome: 'Quénia'),
);

/// A curiosidade do Quénia (`3-carimbado`).
const curiosidadePng = Curiosidade(
  codigo: 'ke',
  pais: 'Quénia',
  sabias: '«Jambo» é olá, em suaíli. Também se fala no norte de Cabo Delgado.',
);

/// A ronda de Moçambique do PNG (`4-a-nossa-bandeira`).
const perguntaMocambique = PerguntaQuiz(
  id: 'cultura-mz',
  enunciado: 'O que representa o verde da bandeira?',
  opcoes: [
    'As riquezas do solo',
    'O continente africano',
    'A paz',
    'As riquezas do subsolo',
  ],
  imagem: 'fl_mz.svg',
  forma: FormaPergunta.imagem,
  cultura: (codigo: 'mz', nome: 'Moçambique'),
);

/// O Duelo4 do PNG: a 1.ª de 8 rondas, os quatro a zero.
PartidaGrupo duelo4Png() => PartidaGrupo(
  id: 'grupo-png',
  origem: const DueloBandeiras(),
  jogadores: [Jogador.tu, ...RepositorioSalasFalso.adversarios],
  perguntas: List.filled(DueloBandeiras.rondas, perguntaDuelo4),
);

/// O Duelo de bandeiras do PNG da cultura: tu com 4, o Nelson com 3.
PartidaGrupo duelo4Cultura({PerguntaQuiz pergunta = perguntaDuelo4}) =>
    PartidaGrupo(
      id: 'grupo-png',
      origem: const DueloBandeiras(),
      jogadores: [Jogador.tu, ...RepositorioSalasFalso.adversarios],
      perguntas: List.filled(DueloBandeiras.rondas, pergunta),
      indice: 3,
      pontos: const {'tu': 3, 'ad': 3, 'mk': 2, 'ne': 3},
    );

/// A pergunta de cultura (ou o fim dela) já aberta.
List<Override> comCultura(CulturaDuelo cultura) => [
  controladorCulturaProvider.overrideWith(() => _CulturaFixa(cultura)),
];

class _CulturaFixa extends ControladorCultura {
  _CulturaFixa(this._cultura);

  final CulturaDuelo _cultura;

  @override
  CulturaDuelo? build() => _cultura;
}

const ayrton = Jogador(id: 'ay', nome: 'Ayrton', iniciais: 'AY');

/// A sala do PNG da classificação: quem a criou foi o Ayrton.
const salaDeAyrton = Sala(
  codigo: codigoPng,
  config: ConfigSala(),
  anfitriao: ayrton,
  jogadores: [ayrton, Jogador.tu],
);

/// A classificação do PNG (`10-classificacao-da-sala`): Mércia 9, tu 8,
/// Nelson 7, Célia 5, Adélia 4 e Ivan 3. Com [empate], tu também com 9.
PartidaGrupo classificacaoPng({bool empate = false}) {
  const mercia = Jogador(id: 'me', nome: 'Mércia', iniciais: 'ME');
  const nelson = Jogador(id: 'nl', nome: 'Nelson', iniciais: 'NL');
  const celia = Jogador(id: 'ce', nome: 'Célia', iniciais: 'CE');
  const ivan = Jogador(id: 'iv', nome: 'Ivan', iniciais: 'IV');
  return PartidaGrupo(
    id: 'grupo-png',
    origem: const JogoDaSala(codigo: codigoPng, config: ConfigSala()),
    jogadores: const [mercia, Jogador.tu, nelson, celia, adelia, ivan],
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
    pontos: {'me': 9, 'tu': empate ? 9 : 8, 'nl': 7, 'ce': 5, 'ad': 4, 'iv': 3},
  );
}
