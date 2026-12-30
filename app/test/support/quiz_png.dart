/// Rondas fixas com as perguntas que os PNG do fluxo mostram, para as
/// capturas se poderem comparar. O resto vem do banco verdadeiro.
library;

import 'dart:math';

import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/features/disciplinas/data/repositorio_quiz.dart';
import 'package:dondza/features/disciplinas/domain/disciplina.dart';
import 'package:dondza/features/disciplinas/domain/fonte_ronda.dart';
import 'package:dondza/features/disciplinas/domain/pergunta_quiz.dart';
import 'package:flutter_riverpod/misc.dart';

/// Substitui o repositório do quiz pelo [RepositorioQuizPng].
List<Override> quizPng() => [
  repositorioQuizProvider.overrideWithValue(RepositorioQuizPng()),
];

class RepositorioQuizPng implements RepositorioQuiz {
  RepositorioQuizPng() : _banco = RepositorioQuizLocal(sorte: Random(1));

  final RepositorioQuizLocal _banco;

  /// A certa de cada pergunta (a primeira de cada ronda é a do PNG).
  static const _certas = {
    'his-png': 1,
    'geo-bandeira-gh': 3,
    'geo-escolhe-ar': 2,
    'geo-mapa-map_2': 2,
    'geo-cultura-mk_torre': 2,
    'mat-png': 1,
    'marra-png': 3,
  };

  /// As explicações, iguais às do banco (his-006 e mat-006).
  static const _explicacoes = {
    'his-png': 'A FRELIMO foi fundada em 1962, em Dar es Salaam, na Tanzânia.',
    'mat-png':
        'Tira 5 aos dois lados: 3x = 12. Divide por 3: x = 4. Confirma: '
        '3 × 4 + 5 = 17.',
    'marra-png': '12 × 12 = 144.',
  };

  @override
  Future<List<Disciplina>> disciplinas() => _banco.disciplinas();

  @override
  Future<ResumoGeografia> geografia() => _banco.geografia();

  @override
  Future<List<PerguntaQuiz>> novaRonda(FonteRonda fonte) async {
    if (fonte is FonteLicao) return _licao;
    // Os lugares da Volta ao mundo: as perguntas verdadeiras.
    if (fonte is FonteLugar) return _banco.novaRonda(fonte);
    // O Sozinho: as perguntas verdadeiras dos passos passados.
    if (fonte is FonteSozinho) return _banco.novaRonda(fonte);
    final (primeira, total) = switch (fonte) {
      FonteDisciplina() => (_qHis, 10),
      FonteTreino(disciplina: 'mat', :final quantidade) => (
        _matDuelo,
        quantidade,
      ),
      FonteTreino(:final quantidade) => (_qHis, quantidade),
      FonteMistura(:final quantidade) => (_matDuelo, quantidade),
      FonteGeo(modo: ModoGeo.bandeira) => (_geoBandeira, 10),
      FonteGeo(modo: ModoGeo.escolhe) => (_geoEscolhe, 10),
      FonteGeo(modo: ModoGeo.mapa) => (_geoMapa, 8),
      FonteGeo(modo: ModoGeo.cultura) => (_geoCultura, 6),
      FonteLicao() => throw StateError('As lições vêm de _licao.'),
      FonteLugar() || FonteSozinho() => throw StateError('Vêm do banco.'),
    };
    return [
      primeira,
      for (var i = 2; i <= total; i++)
        PerguntaQuiz(
          id: '${primeira.id}-$i',
          enunciado: '${primeira.enunciado} ($i)',
          opcoes: primeira.opcoes,
          nivel: primeira.nivel,
          forma: primeira.forma,
          imagem: primeira.imagem,
          imagensOpcoes: primeira.imagensOpcoes,
        ),
    ];
  }

  @override
  Future<Correcao> verificar(String idPergunta, int escolhida) async {
    final base = _certas.keys.where(idPergunta.startsWith).firstOrNull;
    if (base == null) return _banco.verificar(idPergunta, escolhida);
    return Correcao(
      escolhida: escolhida,
      indiceCerto: _certas[base]!,
      explicacao: _explicacoes[base],
    );
  }

  @override
  Future<void> retomar(FonteLicao fonte, List<PerguntaQuiz> perguntas) async {}

  /// As perguntas reportadas como ofensivas.
  final escondidas = <String>[];

  @override
  void esconder(String idPergunta) => escondidas.add(idPergunta);

  /// A Marra do PNG (13-quiz-e-passos/1-pergunta): 10 perguntas; a 3.ª é
  /// a do ecrã e as outras têm as mesmas opções. A certa é sempre a D.
  static final _licao = [
    for (var i = 1; i <= 10; i++)
      PerguntaQuiz(
        id: 'marra-png-$i',
        enunciado: i == 3 ? 'Quanto é 12²?' : 'Quanto é 12²? ($i)',
        opcoes: const ['24', '124', '122', '144'],
        nivel: NivelTrilha.iniciante,
      ),
  ];

  /// A pergunta do PNG do Duelo (e dos treinos de Matemática).
  static const _matDuelo = PerguntaQuiz(
    id: 'mat-png-duelo',
    enunciado: 'Quanto vale x em 3x\u00a0+\u00a05\u00a0=\u00a017?',
    opcoes: ['x = 2', 'x = 4', 'x = 6', 'x = 8'],
    nivel: NivelTrilha.iniciante,
  );

  static const _qHis = PerguntaQuiz(
    id: 'his-png',
    enunciado: 'Em que ano foi fundada a FRELIMO?',
    opcoes: ['1964', '1962', '1970', '1959'],
    nivel: NivelTrilha.iniciante,
  );

  static const _geoBandeira = PerguntaQuiz(
    id: 'geo-bandeira-gh',
    enunciado: 'De que país é esta bandeira?',
    opcoes: ['Moçambique', 'África do Sul', 'França', 'Gana'],
    forma: FormaPergunta.imagem,
    imagem: 'fl_gh.svg',
  );

  static const _geoEscolhe = PerguntaQuiz(
    id: 'geo-escolhe-ar',
    enunciado: 'Toca na bandeira: Argentina',
    opcoes: ['Jamaica', 'Botswana', 'Argentina', 'Ruanda'],
    forma: FormaPergunta.escolherImagem,
    imagensOpcoes: ['fl_jm.svg', 'fl_bw.svg', 'fl_ar.svg', 'fl_rw.svg'],
  );

  static const _geoMapa = PerguntaQuiz(
    id: 'geo-mapa-map_2',
    enunciado: 'Que país tem esta forma?',
    opcoes: ['Itália', 'Índia', 'Brasil', 'Moçambique'],
    forma: FormaPergunta.imagem,
    imagem: 'map_2.svg',
  );

  static const _geoCultura = PerguntaQuiz(
    id: 'geo-cultura-mk_torre',
    enunciado: 'Em que país fica este monumento?',
    opcoes: ['Reino Unido', 'Alemanha', 'França', 'Itália'],
    forma: FormaPergunta.imagem,
    imagem: 'mk_torre.svg',
  );
}
