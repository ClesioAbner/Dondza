import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/documento.dart';
import '../domain/estudo.dart';
import 'gerador_servidor.dart';

/// Quem faz as perguntas de um documento e corrige as respostas abertas.
///
/// - [GeradorServidor]: a IA (Groq), através do servidor que guarda a chave.
/// - [GeradorLocal]: sem rede nem IA, até haver servidor.
abstract interface class GeradorPerguntas {
  Future<PerguntasGeradas> gerar(
    DocumentoLido documento,
    PedidoPerguntas pedido,
  );

  /// Se a [resposta] do aluno diz o mesmo que o [modelo].
  Future<bool> corrigirAberta({
    required String pergunta,
    required String modelo,
    required String resposta,
  });
}

/// As perguntas feitas a partir de um documento.
class PerguntasGeradas {
  const PerguntasGeradas({required this.perguntas, this.disciplina});

  final List<PerguntaGerada> perguntas;

  /// A disciplina do documento, se se reconheceu («Biologia»).
  final String? disciplina;
}

/// Uma pergunta gerada, com a resposta. Só o repositório a vê inteira.
class PerguntaGerada {
  const PerguntaGerada({
    required this.enunciado,
    this.opcoes = const [],
    this.certa,
    this.resposta,
    this.pagina,
  });

  /// Lê uma pergunta do servidor ou do armazenamento; `null` se não está
  /// completa (4 opções e a certa, ou a resposta de uma aberta).
  static PerguntaGerada? deJson(Map<String, Object?> json) {
    final enunciado = json['enunciado'];
    final opcoes = json['opcoes'];
    final certa = json['certa'];
    final resposta = json['resposta'];
    final pagina = json['pagina'];
    if (enunciado is! String || enunciado.trim().isEmpty) return null;
    final lista = opcoes is List ? opcoes.whereType<String>().toList() : [];
    final escolha =
        lista.length == 4 && certa is int && certa >= 0 && certa < 4;
    final aberta = lista.isEmpty && resposta is String && resposta.isNotEmpty;
    if (!escolha && !aberta) return null;
    return PerguntaGerada(
      enunciado: enunciado.trim(),
      opcoes: escolha ? List.unmodifiable(lista) : const [],
      certa: escolha ? certa : null,
      resposta: resposta is String ? resposta : null,
      pagina: pagina is int && pagina > 0 ? pagina : null,
    );
  }

  final String enunciado;

  /// As 4 opções; vazia numa aberta.
  final List<String> opcoes;

  /// O índice da opção certa.
  final int? certa;

  /// A resposta do documento (nas abertas).
  final String? resposta;
  final int? pagina;

  bool get aberta => opcoes.isEmpty;

  Map<String, Object?> toJson() => {
    'enunciado': enunciado,
    if (!aberta) 'opcoes': opcoes,
    'certa': ?certa,
    'resposta': ?resposta,
    'pagina': ?pagina,
  };
}

/// Faz perguntas a partir das frases do documento, sem IA: escolha
/// múltipla «Que palavra falta?» e abertas sobre uma palavra importante.
/// Corrige as abertas pelas palavras em comum com a frase do documento.
class GeradorLocal implements GeradorPerguntas {
  GeradorLocal({Random? sorte}) : _sorte = sorte ?? Random();

  final Random _sorte;

  /// O tamanho das frases que dão perguntas.
  static const _minimo = 40;
  static const _maximo = 180;

  /// As palavras-chave têm pelo menos 6 letras.
  static const _letrasChave = 6;

  @override
  Future<PerguntasGeradas> gerar(
    DocumentoLido documento,
    PedidoPerguntas pedido,
  ) async {
    final frases = _frases(documento);
    final chaves = {
      for (final frase in frases)
        for (final palavra in _palavras(frase.texto))
          if (_eChave(palavra)) normalizar(palavra): palavra,
    };
    final perguntas = <PerguntaGerada>[];
    for (final frase in _espalhar(frases, pedido.quantidade * 2)) {
      if (perguntas.length == pedido.quantidade) break;
      final aberta = switch (pedido.tipo) {
        TipoPergunta.escolhaMultipla => false,
        TipoPergunta.abertas => true,
        TipoPergunta.misturadas => perguntas.length.isOdd,
      };
      final pergunta = aberta
          ? _aberta(frase)
          : _escolha(frase, chaves.values.toList());
      if (pergunta != null) perguntas.add(pergunta);
    }
    return PerguntasGeradas(perguntas: perguntas);
  }

  @override
  Future<bool> corrigirAberta({
    required String pergunta,
    required String modelo,
    required String resposta,
  }) async {
    Set<String> importantes(String texto) => {
      for (final palavra in _palavras(texto))
        if (palavra.length >= 4 && !_vazias.contains(normalizar(palavra)))
          normalizar(palavra),
    };
    final esperadas = importantes(modelo);
    if (esperadas.isEmpty) return resposta.trim().isNotEmpty;
    final comuns = esperadas.intersection(importantes(resposta)).length;
    return comuns >= 3 || comuns / esperadas.length >= 0.3;
  }

  /// As frases de cada página com o tamanho certo para uma pergunta.
  List<({String texto, int pagina})> _frases(DocumentoLido documento) {
    return [
      for (final (i, pagina) in documento.paginas.indexed)
        for (final frase
            in pagina
                .replaceAll(RegExp(r'\s+'), ' ')
                .split(RegExp(r'(?<=[.!?])\s+')))
          if (frase.trim().length >= _minimo &&
              frase.trim().length <= _maximo &&
              _palavras(frase).length >= 6)
            (texto: frase.trim(), pagina: i + 1),
    ];
  }

  /// [quantas] frases espalhadas pelo documento todo.
  List<T> _espalhar<T>(List<T> todas, int quantas) {
    if (todas.length <= quantas) return todas;
    final passo = todas.length / quantas;
    return [for (var i = 0; i < quantas; i++) todas[(i * passo).floor()]];
  }

  PerguntaGerada? _escolha(
    ({String texto, int pagina}) frase,
    List<String> chaves,
  ) {
    final palavra = _chaveDe(frase.texto);
    if (palavra == null) return null;
    final outras = [
      for (final chave in chaves)
        if (normalizar(chave) != normalizar(palavra)) chave,
    ]..shuffle(_sorte);
    // As mais parecidas no tamanho, para não se adivinhar pela forma.
    outras.sort(
      (a, b) => (a.length - palavra.length).abs().compareTo(
        (b.length - palavra.length).abs(),
      ),
    );
    if (outras.length < 3) return null;
    final opcoes = [palavra, ...outras.take(3)]..shuffle(_sorte);
    final lacuna = frase.texto.replaceFirst(
      RegExp('(?<!\\p{L})${RegExp.escape(palavra)}(?!\\p{L})', unicode: true),
      '____',
    );
    return PerguntaGerada(
      enunciado: 'Que palavra falta? «$lacuna»',
      opcoes: opcoes,
      certa: opcoes.indexOf(palavra),
      pagina: frase.pagina,
    );
  }

  PerguntaGerada? _aberta(({String texto, int pagina}) frase) {
    final palavra = _chaveDe(frase.texto);
    if (palavra == null) return null;
    return PerguntaGerada(
      enunciado: 'O que diz o documento sobre «$palavra»?',
      resposta: frase.texto,
      pagina: frase.pagina,
    );
  }

  /// A palavra mais comprida da frase que é palavra-chave.
  String? _chaveDe(String frase) {
    String? melhor;
    for (final palavra in _palavras(frase)) {
      if (_eChave(palavra) && palavra.length > (melhor?.length ?? 0)) {
        melhor = palavra;
      }
    }
    return melhor;
  }

  bool _eChave(String palavra) =>
      palavra.length >= _letrasChave && !_vazias.contains(normalizar(palavra));

  static final _palavra = RegExp(r'\p{L}+', unicode: true);

  static List<String> _palavras(String texto) => [
    for (final m in _palavra.allMatches(texto)) m.group(0)!,
  ];
}

/// Minúsculas e sem acentos, para comparar palavras.
String normalizar(String palavra) {
  const de = 'áàâãäéèêëíìîïóòôõöúùûüç';
  const para = 'aaaaaeeeeiiiiooooouuuuc';
  final buffer = StringBuffer();
  for (final letra in palavra.toLowerCase().split('')) {
    final i = de.indexOf(letra);
    buffer.write(i < 0 ? letra : para[i]);
  }
  return buffer.toString();
}

/// Palavras que não dizem nada sobre a matéria (já sem acentos).
const _vazias = {
  'ainda',
  'antes',
  'apenas',
  'assim',
  'atraves',
  'cada',
  'como',
  'depois',
  'desde',
  'durante',
  'entao',
  'entre',
  'essa',
  'esse',
  'esta',
  'estao',
  'estas',
  'este',
  'estes',
  'isso',
  'isto',
  'mais',
  'mesmo',
  'mesma',
  'muito',
  'muita',
  'muitos',
  'muitas',
  'nesta',
  'neste',
  'nosso',
  'nossa',
  'outra',
  'outro',
  'outras',
  'outros',
  'para',
  'pela',
  'pelo',
  'pelas',
  'pelos',
  'pode',
  'podem',
  'porque',
  'portanto',
  'quais',
  'qual',
  'quando',
  'sempre',
  'sendo',
  'sobre',
  'tambem',
  'todas',
  'todos',
  'tudo',
  'uma',
  'umas',
  'onde',
  'foram',
  'seria',
  'serao',
  'aquela',
  'aquele',
  'aqueles',
  'aquelas',
  'dessa',
  'desse',
  'desta',
  'deste',
  'numa',
  'menos',
  'existe',
  'existem',
  'tinha',
  'tinham',
  'havia',
  'fazer',
  'feito',
  'geralmente',
  'principalmente',
  'exemplo',
  'seguinte',
  'seguintes',
  'diferentes',
  'importante',
  'importantes',
  'grande',
  'grandes',
};

/// Com `--dart-define=DONDZA_IA_URL=https://…` a app usa a IA do servidor;
/// sem ele, o [GeradorLocal].
final geradorPerguntasProvider = Provider<GeradorPerguntas>((_) {
  const endereco = String.fromEnvironment('DONDZA_IA_URL');
  return endereco.isEmpty
      ? GeradorLocal()
      : GeradorServidor(Uri.parse(endereco));
});
