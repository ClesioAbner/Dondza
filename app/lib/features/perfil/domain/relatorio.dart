/// O Relatório do dia: quanto da meta se fez hoje, como correu cada
/// disciplina e uma dica para amanhã. As contas vêm do registo do dia.
library;

import '../../progresso/domain/registo_estudo.dart';

/// Como correu uma disciplina hoje.
enum Avaliacao {
  muitoBem('Muito bem'),
  praticarMais('Praticar mais');

  const Avaliacao(this.texto);

  final String texto;

  /// A partir desta parte de certas, «Muito bem».
  static const limiteBom = 0.7;

  static Avaliacao de(Contagem contagem) =>
      contagem.certas >= contagem.respostas * limiteBom
      ? muitoBem
      : praticarMais;
}

/// O nome e a imagem de uma disciplina, do catálogo.
typedef InfoDisciplina = ({String nome, String imagem});

/// Uma disciplina do relatório: «Matemática · 8 perguntas · Muito bem».
class LinhaRelatorio {
  const LinhaRelatorio({
    required this.nome,
    required this.imagem,
    required this.perguntas,
    required this.avaliacao,
  });

  final String nome;

  /// Ficheiro em `assets/img/`.
  final String imagem;
  final int perguntas;
  final Avaliacao avaliacao;

  /// «8 perguntas» (ou «1 pergunta»).
  String get textoPerguntas =>
      perguntas == 1 ? '1 pergunta' : '$perguntas perguntas';
}

class RelatorioDia {
  const RelatorioDia({
    required this.percentagem,
    required this.linhas,
    required this.dica,
  });

  /// O relatório de [dia] (`null`: hoje ainda não respondeu), com a [meta]
  /// diária. As disciplinas fora de [catalogo] ficam de fora.
  factory RelatorioDia.de(
    DiaEstudo? dia, {
    required int meta,
    required Map<String, InfoDisciplina> catalogo,
  }) {
    final respostas = dia?.respostas ?? 0;
    final contagens = [
      for (final MapEntry(:key, :value) in (dia?.disciplinas ?? {}).entries)
        if (catalogo[key] case final info?) (info: info, contagem: value),
    ]..sort((a, b) => b.contagem.respostas.compareTo(a.contagem.respostas));

    // A dica fala da disciplina mais fraca do dia.
    final fracas = [
      for (final c in contagens)
        if (Avaliacao.de(c.contagem) == Avaliacao.praticarMais) c,
    ]..sort((a, b) => _taxa(a.contagem).compareTo(_taxa(b.contagem)));

    return RelatorioDia(
      percentagem: meta <= 0 ? 0 : (respostas * 100 / meta).round(),
      linhas: [
        for (final c in contagens)
          LinhaRelatorio(
            nome: c.info.nome,
            imagem: c.info.imagem,
            perguntas: c.contagem.respostas,
            avaliacao: Avaliacao.de(c.contagem),
          ),
      ],
      dica: switch ((respostas, fracas)) {
        (0, _) =>
          'Ainda não respondeste a perguntas hoje. Uma lição curta já conta.',
        (_, [final fraca, ...]) =>
          'Amanhã, faz uma lição de ${fraca.info.nome} antes das batalhas.',
        _ => 'Bom trabalho! Amanhã, continua ao mesmo ritmo.',
      },
    );
  }

  static double _taxa(Contagem c) =>
      c.respostas == 0 ? 0 : c.certas / c.respostas;

  /// Pode passar de 100 («110%»).
  final int percentagem;
  final List<LinhaRelatorio> linhas;
  final String dica;

  /// «110%».
  String get textoPercentagem => '$percentagem%';
}
