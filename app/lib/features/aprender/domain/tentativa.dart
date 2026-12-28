import 'aula.dart';

/// Como vai a pergunta de aquecimento: a última opção tocada e quantas
/// vezes já errou. Depois de acertar, fica fechada.
class Tentativa {
  const Tentativa(this.pergunta, {this.escolhida, this.erros = 0});

  final Aquecimento pergunta;

  /// A última opção tocada; `null` antes de responder.
  final int? escolhida;

  /// Quantas vezes tocou numa opção errada.
  final int erros;

  bool get respondeu => escolhida != null;
  bool get acertou {
    final i = escolhida;
    return i != null && pergunta.acertou(i);
  }

  bool get errou => respondeu && !acertou;

  /// O texto da opção tocada.
  String? get resposta => switch (escolhida) {
    final i? => pergunta.opcoes[i],
    null => null,
  };

  /// Toca na [opcao]. Errar deixa tocar noutra; acertar fecha a pergunta.
  Tentativa escolher(int opcao) {
    if (acertou || opcao < 0 || opcao >= pergunta.opcoes.length) return this;
    return Tentativa(
      pergunta,
      escolhida: opcao,
      erros: pergunta.acertou(opcao) ? erros : erros + 1,
    );
  }
}
