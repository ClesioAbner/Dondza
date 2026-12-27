import 'pergunta_quiz.dart';

/// Uma resposta já corrigida.
class RespostaDada {
  const RespostaDada({required this.pergunta, required this.correcao});

  final PerguntaQuiz pergunta;
  final Correcao correcao;

  String get escolhida => pergunta.opcoes[correcao.escolhida];
  String get certa => pergunta.opcoes[correcao.indiceCerto];
}

/// O estado de uma ronda: escolher → Verificar → certa ou errada →
/// Continuar, até à última pergunta; depois o fim com a revisão.
class Ronda {
  const Ronda({
    required this.perguntas,
    this.indice = 0,
    this.escolhida,
    this.correcao,
    this.respostas = const [],
  });

  final List<PerguntaQuiz> perguntas;

  /// A pergunta em jogo (igual a [total] quando a ronda acabou).
  final int indice;

  /// A opção escolhida na pergunta em jogo.
  final int? escolhida;

  /// A correcção da pergunta em jogo, depois de «Verificar».
  final Correcao? correcao;

  /// As respostas já corrigidas, pela ordem.
  final List<RespostaDada> respostas;

  int get total => perguntas.length;
  bool get terminada => indice >= total;
  bool get verificada => correcao != null;

  PerguntaQuiz get atual => perguntas[indice];

  /// «1/10».
  String get contador => '${indice + 1}/$total';

  /// A barra do topo: as perguntas já respondidas (0 % na primeira).
  double get progresso => total == 0 ? 0 : respostas.length / total;

  int get acertos => respostas.where((r) => r.correcao.certa).length;

  /// Cada certa vale 10 XP (como no Caminho).
  static const xpPorCerta = 10;

  /// O XP da ronda: «+40 XP».
  int get xp => acertos * xpPorCerta;

  /// As erradas, com a resposta certa, para a revisão do fim.
  List<RespostaDada> get erros =>
      respostas.where((r) => !r.correcao.certa).toList(growable: false);

  Ronda escolher(int opcao) {
    if (terminada || verificada) return this;
    return Ronda(
      perguntas: perguntas,
      indice: indice,
      escolhida: opcao,
      respostas: respostas,
    );
  }

  Ronda corrigir(Correcao correcao) {
    if (terminada || verificada) return this;
    return Ronda(
      perguntas: perguntas,
      indice: indice,
      escolhida: correcao.escolhida,
      correcao: correcao,
      respostas: [
        ...respostas,
        RespostaDada(pergunta: atual, correcao: correcao),
      ],
    );
  }

  Ronda seguinte() {
    if (!verificada) return this;
    return Ronda(
      perguntas: perguntas,
      indice: indice + 1,
      respostas: respostas,
    );
  }
}
