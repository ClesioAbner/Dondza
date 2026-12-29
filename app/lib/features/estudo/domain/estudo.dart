import 'dart:math' as math;

import '../../../core/relogio.dart';
import 'documento.dart';

/// «Como respondes» (Nova sessão): escolher entre 4 opções, escrever, ou
/// as duas misturadas.
enum TipoPergunta {
  escolhaMultipla('Escolher'),
  abertas('Escrever'),
  misturadas('As duas');

  const TipoPergunta(this.texto);

  final String texto;
}

/// As regras do estudo com documentos.
abstract final class RegrasEstudo {
  /// «Quantas perguntas queres?»: começa em 10 (ou no máximo, se for
  /// menor).
  static const quantidadeInicial = 10;

  /// O tecto, por muito grande que seja o documento.
  static const quantidadeMaxima = 30;

  /// Enquanto o servidor não diz quantas o documento aguenta: 3 por página.
  static const perguntasPorPagina = 3;

  /// O tempo de uma pergunta, para o «cerca de 6 minutos».
  static const segundosPorPergunta = 35;

  /// Como nas lições do Caminho.
  static const xpPorCerta = 10;

  /// Quantas perguntas um documento de [paginas] aguenta: de 1 a 30.
  static int maximoPara(int paginas) =>
      math.min(quantidadeMaxima, math.max(1, paginas * perguntasPorPagina));

  /// A primeira escolha da régua: a [ultima] (se a houver) ou 10, sem
  /// passar do [maximo].
  static int quantidadeParaComecar(int maximo, {int? ultima}) =>
      (ultima ?? quantidadeInicial).clamp(1, maximo);

  /// «cerca de 6 minutos»: 35 segundos por pergunta, arredondado ao
  /// minuto (pelo menos 1).
  static String tempoPara(int quantidade) {
    final minutos = math.max(
      1,
      (quantidade * segundosPorPergunta / 60).round(),
    );
    return minutos == 1 ? 'cerca de 1 minuto' : 'cerca de $minutos minutos';
  }

  /// «Criar 10 perguntas», «Criar 1 pergunta».
  static String botaoCriar(int quantidade) =>
      quantidade == 1 ? 'Criar 1 pergunta' : 'Criar $quantidade perguntas';
}

/// O nome de um ficheiro sem a extensão: «Célula.pdf» → «Célula».
String tituloDoFicheiro(String nome) {
  final ponto = nome.lastIndexOf('.');
  return ponto > 0 ? nome.substring(0, ponto) : nome;
}

/// Quando foi [data], visto [agora]: «hoje», «ontem», o dia da semana na
/// última semana («sábado») e, antes disso, «12 de dez.».
String quandoFoi(DateTime data, DateTime agora) {
  final dias = diasEntre(data, agora);
  if (dias <= 0) return 'hoje';
  if (dias == 1) return 'ontem';
  if (dias < 7) return _diasDaSemana[data.weekday - 1];
  return '${data.day} de ${_meses[data.month - 1]}';
}

const _diasDaSemana = [
  'segunda',
  'terça',
  'quarta',
  'quinta',
  'sexta',
  'sábado',
  'domingo',
];

const _meses = [
  'jan.',
  'fev.',
  'mar.',
  'abr.',
  'maio',
  'jun.',
  'jul.',
  'ago.',
  'set.',
  'out.',
  'nov.',
  'dez.',
];

/// O que o aluno pediu na Nova sessão.
class PedidoPerguntas {
  const PedidoPerguntas({required this.tipo, required this.quantidade});

  final TipoPergunta tipo;
  final int quantidade;
}

/// O progresso real da criação, se o servidor o der (A criar): «3 de 12
/// páginas lidas», «4 de 10 perguntas prontas».
class ProgressoCriacao {
  const ProgressoCriacao({
    required this.paginasLidas,
    required this.paginas,
    required this.prontas,
    required this.perguntas,
  });

  final int paginasLidas;
  final int paginas;
  final int prontas;
  final int perguntas;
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

  /// A página do documento de onde vem («Gerada por IA, página 3»).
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
    this.paginas,
    this.criado,
  });

  final String id;

  /// As páginas do ficheiro e quando se enviou; `null` nos documentos
  /// guardados antes de se saberem.
  final int? paginas;
  final DateTime? criado;

  /// O nome do ficheiro («Célula.pdf»).
  final String nome;

  /// A disciplina, se a IA a reconheceu («Biologia»).
  final String? disciplina;
  final List<PerguntaEstudo> perguntas;

  /// As perguntas respondidas na última vez: id → se acertou.
  final Map<String, bool> respostas;

  /// As perguntas reportadas: já não contam.
  final Set<String> reportadas;

  /// «Biologia, Célula»: a disciplina, se se reconheceu, e o nome sem a
  /// extensão.
  String get titulo => [?disciplina, tituloDoFicheiro(nome)].join(', ');

  /// «12 páginas, ontem» (Estudar); sem as páginas, só quando.
  String detalheLista(DateTime agora) => [
    if (paginas case final n?) textoPaginas(n),
    if (criado case final data?) quandoFoi(data, agora),
  ].join(', ');

  /// A percentagem certa da última sessão acabada; `null` se ainda não
  /// acabou nenhuma.
  int? get percentagem {
    final total = ativas.length;
    if (!terminado || total == 0) return null;
    return (certas * 100 / total).round();
  }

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
