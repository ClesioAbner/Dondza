/// Dados do Sozinho (`11-sozinho`) para testes e capturas.
library;

import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/features/caminho/data/repositorio_caminho.dart';
import 'package:dondza/features/disciplinas/data/repositorio_quiz.dart';
import 'package:dondza/features/disciplinas/domain/disciplina.dart';
import 'package:dondza/features/disciplinas/domain/fonte_ronda.dart';
import 'package:dondza/features/disciplinas/domain/pergunta_quiz.dart';
import 'package:flutter_riverpod/misc.dart';

import 'dados_caminho.dart';
import 'quiz_png.dart';

/// Matemática com [mat] passos do Iniciante e Português com [por].
List<Override> passadosSozinho({int mat = 2, int por = 2}) => [
  repositorioCaminhoProvider.overrideWithValue(
    RepositorioCaminhoMemoria({
      if (mat > 0) 'mat': progressoAte(NivelTrilha.iniciante, mat),
      if (por > 0) 'por': progressoAte(NivelTrilha.iniciante, por),
    }),
  ),
];

/// O quiz do PNG, com o Sozinho do `11-sozinho-resultado`: a 1.ª pergunta
/// é «Quanto é 12²?» e a 2.ª «Há ou à?»; a certa é sempre a primeira opção.
List<Override> quizSozinhoPng() => [
  repositorioQuizProvider.overrideWithValue(RepositorioQuizSozinhoPng()),
];

class RepositorioQuizSozinhoPng implements RepositorioQuiz {
  final _png = RepositorioQuizPng();

  static final _perguntas = [
    const PerguntaQuiz(
      id: 'sozinho-1',
      enunciado: 'Quanto é 12²?',
      opcoes: ['144', '24', '124', '122'],
      origem: 'Matemática, passo 3',
    ),
    const PerguntaQuiz(
      id: 'sozinho-2',
      enunciado: 'Há ou à?',
      opcoes: ['Há', 'À', 'Ha', 'A'],
      origem: 'Português, passo 1',
    ),
    for (var i = 3; i <= 10; i++)
      PerguntaQuiz(
        id: 'sozinho-$i',
        enunciado: 'Pergunta $i',
        opcoes: const ['a', 'b', 'c', 'd'],
        origem: 'Matemática, passo 1',
      ),
  ];

  @override
  Future<List<PerguntaQuiz>> novaRonda(FonteRonda fonte) async =>
      fonte is FonteSozinho ? _perguntas : _png.novaRonda(fonte);

  @override
  Future<Correcao> verificar(String idPergunta, int escolhida) async {
    if (!idPergunta.startsWith('sozinho-')) {
      return _png.verificar(idPergunta, escolhida);
    }
    return Correcao(
      escolhida: escolhida,
      indiceCerto: 0,
      explicacao: idPergunta == 'sozinho-1' ? '12 × 12 = 144.' : null,
    );
  }

  @override
  Future<List<Disciplina>> disciplinas() => _png.disciplinas();

  @override
  Future<ResumoGeografia> geografia() => _png.geografia();

  @override
  Future<void> retomar(FonteLicao fonte, List<PerguntaQuiz> perguntas) =>
      _png.retomar(fonte, perguntas);

  @override
  void esconder(String idPergunta) => _png.esconder(idPergunta);
}
