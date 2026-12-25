/// O tipo de perguntas a gerar (Opcoes).
enum TipoPergunta {
  escolhaMultipla('Escolha múltipla'),
  abertas('Perguntas abertas'),
  misturadas('Misturadas');

  const TipoPergunta(this.texto);

  final String texto;
}

/// As regras do estudo com documentos.
abstract final class RegrasEstudo {
  /// «Quantas» (Opcoes).
  static const quantidades = [5, 10, 20];
  static const quantidadeInicial = 10;

  /// Como nas lições do Caminho.
  static const xpPorCerta = 10;
}

/// O que o aluno pediu em Opcoes.
class PedidoPerguntas {
  const PedidoPerguntas({required this.tipo, required this.quantidade});

  final TipoPergunta tipo;
  final int quantidade;
}

/// Uma pergunta gerada como chega ao cliente: sem a resposta. Quem corrige
/// é o repositório, como fará o servidor.
class PerguntaEstudo {
  const PerguntaEstudo({
    required this.id,
    required this.enunciado,
    this.opcoes = const [],
    this.pagina,
  });

  /// Estável: `<documento>-<n>`.
  final String id;
  final String enunciado;

  /// As 4 opções; vazia numa pergunta aberta.
  final List<String> opcoes;

  /// A página do documento de onde vem («Gerada por IA · página 3»).
  final int? pagina;

  /// Pergunta aberta (Aberta): escreve-se a resposta.
  bool get aberta => opcoes.isEmpty;
}

/// A correcção de uma resposta aberta: se está certa e a resposta do
/// documento, para comparar.
class CorrecaoAberta {
  const CorrecaoAberta({required this.certa, required this.respostaModelo});

  final bool certa;
  final String respostaModelo;
}

/// Os motivos de Reportar.
enum MotivoReporte {
  respostaErrada('A resposta está errada'),
  ofensivo('Conteúdo ofensivo'),
  foraDoDocumento('Não está no meu documento'),
  outro('Outro problema');

  const MotivoReporte(this.texto);

  final String texto;
}

/// Um documento já com perguntas, como aparece em Estudar.
class DocumentoEstudo {
  const DocumentoEstudo({
    required this.id,
    required this.nome,
    required this.perguntas,
    this.disciplina,
    this.respostas = const {},
    this.reportadas = const {},
  });

  final String id;

  /// O nome do ficheiro («Célula.pdf»).
  final String nome;

  /// A disciplina, se a IA a reconheceu («Biologia»).
  final String? disciplina;
  final List<PerguntaEstudo> perguntas;

  /// As perguntas respondidas na última vez: id → se acertou.
  final Map<String, bool> respostas;

  /// As perguntas reportadas: já não contam.
  final Set<String> reportadas;

  /// «Biologia · Célula.pdf».
  String get titulo => [?disciplina, nome].join(' · ');

  /// As perguntas que contam (as não reportadas).
  List<PerguntaEstudo> get ativas => [
    for (final p in perguntas)
      if (!reportadas.contains(p.id)) p,
  ];

  /// As que ainda falta responder, pela ordem.
  List<PerguntaEstudo> get porResponder => [
    for (final p in ativas)
      if (!respostas.containsKey(p.id)) p,
  ];

  /// As erradas da última vez (Rever erros).
  List<PerguntaEstudo> get erradas => [
    for (final p in ativas)
      if (respostas[p.id] == false) p,
  ];

  int get respondidas => ativas.length - porResponder.length;
  int get certas => ativas.where((p) => respostas[p.id] ?? false).length;
  bool get terminado => porResponder.isEmpty;

  /// Só perguntas abertas.
  bool get soAbertas => perguntas.every((p) => p.aberta);

  /// «10 perguntas · 80% certas» ou «8 abertas · por acabar».
  String get detalhe {
    final total = ativas.length;
    final quais = '$total ${soAbertas ? 'abertas' : 'perguntas'}';
    if (!terminado) return '$quais · por acabar';
    final percentagem = total == 0 ? 0 : (certas * 100 / total).round();
    return '$quais · $percentagem% certas';
  }
}

/// O fim de um estudo (FimEstudo).
class ResultadoEstudo {
  const ResultadoEstudo({
    required this.documento,
    required this.certas,
    required this.total,
    required this.xp,
    required this.tempo,
    required this.temErros,
  });

  final String documento;
  final int certas;
  final int total;
  final int xp;
  final Duration tempo;

  /// Se há erradas para «Rever erros».
  final bool temErros;

  /// «6 min» (pelo menos 1).
  String get textoTempo {
    final minutos = tempo.inSeconds / 60;
    return '${minutos < 1 ? 1 : minutos.round()} min';
  }
}
