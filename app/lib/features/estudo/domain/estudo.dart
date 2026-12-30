import 'dart:math' as math;

import '../../../core/relogio.dart';
import '../../disciplinas/domain/pergunta_quiz.dart';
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

  /// A barra tem um traço por pergunta até 15; acima é contínua.
  static const marcasAte = 15;

  /// As dicas de «Pedir dica» por dia (voltam à meia-noite de Maputo).
  static const dicasPorDia = 3;

  /// O serviço de IA que faz as perguntas (`0-antes-de-enviar`), da
  /// configuração: `--dart-define=DONDZA_IA_SERVICO=…`.
  static const servicoIa = String.fromEnvironment(
    'DONDZA_IA_SERVICO',
    defaultValue: 'Groq',
  );

  /// Uma figura só aparece com 600 píxeis de largura ou mais.
  static const larguraMinimaFigura = 600;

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

/// A figura de uma pergunta: sempre um recorte do documento da pessoa
/// (nunca da internet, de IA ou da app). [x], [y] e [raio] (de 0 a 1, na
/// largura) dizem onde a app desenha o círculo laranja.
class FiguraPergunta {
  const FiguraPergunta({
    required this.url,
    required this.largura,
    required this.altura,
    this.x,
    this.y,
    this.raio,
  });

  /// Lê a figura do servidor ou do telemóvel; `null` se lhe falta algo.
  static FiguraPergunta? deJson(Object? json) {
    if (json is! Map) return null;
    final url = json['url'];
    final largura = json['largura'];
    final altura = json['altura'];
    if (url is! String || url.isEmpty || largura is! int || altura is! int) {
      return null;
    }
    double? fracao(Object? v) =>
        v is num && v >= 0 && v <= 1 ? v.toDouble() : null;
    return FiguraPergunta(
      url: url,
      largura: largura,
      altura: altura,
      x: fracao(json['x']),
      y: fracao(json['y']),
      raio: fracao(json['raio']),
    );
  }

  final String url;

  /// Em píxeis, do recorte.
  final int largura;
  final int altura;
  final double? x;
  final double? y;
  final double? raio;

  /// Pequena demais: a pergunta sai sem figura.
  bool get mostrar => largura >= RegrasEstudo.larguraMinimaFigura && altura > 0;

  /// O círculo só se vier a posição toda.
  bool get temCirculo => x != null && y != null && raio != null;

  Map<String, Object?> toJson() => {
    'url': url,
    'largura': largura,
    'altura': altura,
    'x': ?x,
    'y': ?y,
    'raio': ?raio,
  };
}

/// O pedaço da página onde está a resposta, com o que se sublinha. É o
/// texto exacto do documento (sem recorte da página por agora).
class ExcertoDocumento {
  const ExcertoDocumento({
    required this.texto,
    this.pagina,
    this.destaques = const [],
  });

  final String texto;
  final int? pagina;

  /// Os pedaços de [texto] sublinhados a laranja.
  final List<String> destaques;

  /// «No teu documento, página 3».
  String get titulo =>
      pagina == null ? 'No teu documento' : 'No teu documento, página $pagina';
}

/// A correcção de uma escolha: a certa, o pedaço do documento e, se a IA
/// a deu, a explicação («É no cloroplasto que a planta faz o alimento.»).
class CorrecaoEstudo {
  const CorrecaoEstudo({required this.correcao, this.excerto, this.explicacao});

  final Correcao correcao;
  final ExcertoDocumento? excerto;
  final String? explicacao;

  bool get certa => correcao.certa;
}

/// Uma ideia da resposta do documento e se a pessoa a disse.
typedef IdeiaComparada = ({String texto, bool dita});

/// Uma pergunta gerada como chega ao cliente: sem a resposta. Quem corrige
/// é o repositório, como fará o servidor.
class PerguntaEstudo {
  const PerguntaEstudo({
    required this.id,
    required this.enunciado,
    this.opcoes = const [],
    this.pagina,
    this.figura,
  });

  /// Estável: `<documento>-<n>`.
  final String id;
  final String enunciado;

  /// As 4 opções; vazia numa pergunta aberta.
  final List<String> opcoes;

  /// A página do documento de onde vem («Do teu documento, página 3»).
  final int? pagina;

  /// O recorte do documento, se a pergunta tem figura.
  final FiguraPergunta? figura;

  /// Pergunta aberta (Aberta): escreve-se a resposta.
  bool get aberta => opcoes.isEmpty;
}

/// A correcção de uma resposta escrita, comparada por ideias e não
/// palavra a palavra: as ideias ditas levam visto, as que faltam «Faltou».
class CorrecaoAberta {
  const CorrecaoAberta({
    required this.certa,
    required this.respostaModelo,
    this.ideias = const [],
    this.excerto,
  });

  final bool certa;

  /// A resposta do documento.
  final String respostaModelo;
  final List<IdeiaComparada> ideias;
  final ExcertoDocumento? excerto;

  /// «Disseste as duas ideias.», «Faltou uma ideia.», «Ainda não é isto.»
  String get titulo {
    final ditas = ideias.where((i) => i.dita).length;
    final faltam = ideias.length - ditas;
    if (ideias.isEmpty) {
      return certa ? 'Disseste a ideia.' : 'Ainda não é isto.';
    }
    if (faltam == 0) {
      return switch (ideias.length) {
        1 => 'Disseste a ideia.',
        2 => 'Disseste as duas ideias.',
        3 => 'Disseste as três ideias.',
        final n => 'Disseste as $n ideias.',
      };
    }
    if (ditas == 0) return 'Ainda não é isto.';
    return faltam == 1 ? 'Faltou uma ideia.' : 'Faltaram $faltam ideias.';
  }

  /// «Não concordo com a correcção»: conta como certa.
  CorrecaoAberta aceite() => CorrecaoAberta(
    certa: true,
    respostaModelo: respostaModelo,
    ideias: ideias,
    excerto: excerto,
  );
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

/// Uma pergunta que falhou, para «Falta-te perceber estas».
class FalhadaEstudo {
  const FalhadaEstudo({
    required this.pergunta,
    required this.numero,
    this.excerto,
  });

  final PerguntaEstudo pergunta;

  /// A ordem na sessão («Pergunta 3»).
  final int numero;
  final ExcertoDocumento? excerto;

  /// «Pergunta 3, página 3».
  String get detalhe => [
    'Pergunta $numero',
    if (pergunta.pagina case final p?) 'página $p',
  ].join(', ');
}

/// O fim de uma sessão (`11-resultado`).
class ResultadoEstudo {
  const ResultadoEstudo({
    required this.documento,
    required this.marcas,
    required this.tempo,
    this.falhadas = const [],
    this.xp = 0,
  });

  final String documento;

  /// Uma por pergunta, pela ordem: se acertou.
  final List<bool> marcas;
  final Duration tempo;
  final List<FalhadaEstudo> falhadas;
  final int xp;

  int get certas => marcas.where((c) => c).length;
  int get total => marcas.length;

  /// «6 minutos» (pelo menos 1).
  String get textoTempo {
    final minutos = math.max(1, (tempo.inSeconds / 60).round());
    return minutos == 1 ? '1 minuto' : '$minutos minutos';
  }

  /// «Marrar as 2 que falhei», «Marrar a que falhei».
  String get textoMarrar => falhadas.length == 1
      ? 'Marrar a que falhei'
      : 'Marrar as ${falhadas.length} que falhei';
}
