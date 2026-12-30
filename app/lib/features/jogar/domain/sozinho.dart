/// As regras e os textos do Sozinho (`11-sozinho`). Sem widgets: os testes
/// lêem-nos.
library;

import '../../disciplinas/domain/fonte_ronda.dart';

/// Quantas perguntas pode ter um Sozinho; 20 e 30 só com perguntas que
/// cheguem.
const quantidadesSozinho = [10, 20, 30];

/// A escolha de «Tudo misturado» (na rota e na [FonteSozinho]).
const tudoMisturado = FonteMistura.id;

/// Uma linha do Sozinho: uma disciplina com passos passados, ou «Tudo
/// misturado».
class OpcaoSozinho {
  const OpcaoSozinho({
    required this.id,
    required this.nome,
    required this.imagem,
    required this.passos,
    required this.perguntas,
  });

  /// `mat`, ou [tudoMisturado].
  final String id;
  final String nome;

  /// A imagem da linha (`disciplinas/disc_matematica.png`).
  final String imagem;

  /// Os passos passados de onde vêm as perguntas.
  final List<PassoPassado> passos;

  /// Quantas perguntas há nesses passos.
  final int perguntas;

  /// «2 passos».
  String get textoPassos =>
      passos.length == 1 ? '1 passo' : '${passos.length} passos';

  /// Se dá para [quantidade] perguntas (10 dá sempre).
  bool chega(int quantidade) =>
      quantidade == quantidadesSozinho.first || perguntas >= quantidade;

  /// As perguntas de [quantidade].
  FonteSozinho fonte(int quantidade) =>
      FonteSozinho(disciplina: id, passos: passos, quantidade: quantidade);

  /// «Tudo misturado»: os passos de todas as [disciplinas].
  static OpcaoSozinho tudo(List<OpcaoSozinho> disciplinas) => OpcaoSozinho(
    id: tudoMisturado,
    nome: 'Tudo misturado',
    imagem: 'modo_sozinho.svg',
    passos: [for (final d in disciplinas) ...d.passos],
    perguntas: disciplinas.fold(0, (soma, d) => soma + d.perguntas),
  );
}

/// «Sozinho, tudo misturado» / «Sozinho, Matemática».
String subtituloSozinho(OpcaoSozinho opcao) => opcao.id == tudoMisturado
    ? 'Sozinho, tudo misturado'
    : 'Sozinho, ${opcao.nome}';

/// A frase debaixo do «8 em 10».
String fraseSozinho({required int certas, required int total}) {
  final falhadas = total - certas;
  if (falhadas == 0) return 'Maningue nice!\nNão falhaste nenhuma.';
  final faltaram = switch (falhadas) {
    1 => 'Só te faltou uma.',
    2 => 'Só te faltaram duas.',
    _ => 'Faltaram-te $falhadas.',
  };
  if (certas * 10 >= total * 8) return 'Maningue nice!\n$faltaram';
  if (certas * 2 >= total) return 'Vais bem.\n$faltaram';
  return 'Continua a treinar.\n$faltaram';
}

/// «Rever as 2 que falhei» / «Rever a que falhei».
String textoRever(int falhadas) =>
    falhadas == 1 ? 'Rever a que falhei' : 'Rever as $falhadas que falhei';
