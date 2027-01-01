import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/espera_dados.dart';
import '../../design/design.dart';
import 'texto_legal.dart';

/// Um bloco de um ponto: um parágrafo, uma frase forte, linhas em duas
/// colunas ou uma lista de frases.
sealed class BlocoLegal {
  const BlocoLegal();

  /// O texto do bloco, sem maneiras (para procurar e comparar).
  Iterable<List<Pedaco>> get partes;
}

/// `p`: texto de 16,5 com linhas de 25.
final class BlocoTexto extends BlocoLegal {
  const BlocoTexto(this.pedacos);
  final List<Pedaco> pedacos;

  @override
  Iterable<List<Pedaco>> get partes => [pedacos];
}

/// `forte`: 20/700, todo a marcador.
final class BlocoForte extends BlocoLegal {
  const BlocoForte(this.pedacos);
  final List<Pedaco> pedacos;

  @override
  Iterable<List<Pedaco>> get partes => [pedacos];
}

/// `linhas`: o nome a negrito e a explicação, linha a linha.
final class BlocoLinhas extends BlocoLegal {
  const BlocoLinhas(this.linhas);
  final List<({List<Pedaco> nome, List<Pedaco> explicacao})> linhas;

  @override
  Iterable<List<Pedaco>> get partes => [
    for (final l in linhas) ...[l.nome, l.explicacao],
  ];
}

/// `lista`: uma frase por linha.
final class BlocoLista extends BlocoLegal {
  const BlocoLista(this.frases);
  final List<List<Pedaco>> frases;

  @override
  Iterable<List<Pedaco>> get partes => frases;
}

/// Um ponto do texto: o título e os blocos.
@immutable
class PontoLegal {
  const PontoLegal(this.titulo, this.blocos);

  final String titulo;
  final List<BlocoLegal> blocos;
}

/// Um texto legal já lido: a capa (título, cor, Dondo, «Em vigor desde…»,
/// minutos), «O que mais importa» e os pontos.
@immutable
class DocumentoLegal {
  const DocumentoLegal({
    required this.titulo,
    required this.cor,
    required this.vigor,
    required this.pontos,
    this.dondo,
    this.minutos,
    this.importa = const [],
    this.numerado = true,
  });

  /// Um texto de `textos.json`. Em `importa`, o que está entre
  /// `*asteriscos*` vai a marcador.
  factory DocumentoLegal.doJson(Map<String, Object?> json) {
    List<Pedaco> lido(Object? valor) => pedacosDe(valor! as String);
    return DocumentoLegal(
      titulo: json['titulo']! as String,
      cor: CorCapa.doNome(json['cor'] as String?),
      dondo: switch (json['dondo']) {
        final String nome => 'assets/img/dondo3d/$nome',
        _ => null,
      },
      minutos: json['minutos'] as int?,
      vigor: pedacosDe(json['vigor'] as String? ?? ''),
      importa: [
        for (final frase in (json['importa'] as List? ?? const []))
          pedacosDe(frase as String, marcadores: true),
      ],
      pontos: [
        for (final ponto
            in (json['pontos']! as List).cast<Map<String, Object?>>())
          PontoLegal(ponto['titulo']! as String, [
            for (final bloco
                in (ponto['blocos']! as List).cast<List<Object?>>())
              switch (bloco) {
                ['p', final texto] => BlocoTexto(lido(texto)),
                ['forte', final texto] => BlocoForte(lido(texto)),
                ['linhas', final List<Object?> linhas] => BlocoLinhas([
                  for (final linha in linhas.cast<List<Object?>>())
                    (nome: lido(linha[0]), explicacao: lido(linha[1])),
                ]),
                ['lista', final List<Object?> frases] => BlocoLista([
                  for (final frase in frases) lido(frase),
                ]),
                _ => throw FormatException('Bloco desconhecido: $bloco'),
              },
          ]),
      ],
    );
  }

  /// A página dos Créditos (`creditos.html`): o `h1` é o título, o
  /// `p.d` o «Em vigor desde…», cada `h2` abre um ponto, `p` é um
  /// parágrafo e `ul` uma lista. Sem números, sem Dondo, capa menta.
  factory DocumentoLegal.doHtml(String html) {
    // Os espaços por preencher da página (`<mark>[ASSIM]</mark>`) ficam
    // como os do JSON (`[[ASSIM]]`).
    final pagina = html.replaceAllMapped(
      RegExp(r'<mark>\[([^\]]*)\]</mark>'),
      (m) => '[[${m[1]}]]',
    );
    final titulo = RegExp(r'<h1>(.*?)</h1>', dotAll: true).firstMatch(pagina);
    final inicio = pagina.indexOf('<main>');
    final fim = pagina.lastIndexOf('</main>');
    final corpo = inicio < 0
        ? pagina
        : pagina.substring(inicio + 6, fim < 0 ? pagina.length : fim);

    var vigor = const <Pedaco>[];
    final pontos = <PontoLegal>[];
    String? tituloPonto;
    var blocos = <BlocoLegal>[];
    void fecharPonto() {
      if (tituloPonto != null) pontos.add(PontoLegal(tituloPonto, blocos));
      blocos = [];
    }

    final elemento = RegExp(r'<(h2|p|ul)([^>]*)>(.*?)</\1>', dotAll: true);
    for (final m in elemento.allMatches(corpo)) {
      final dentro = m[3]!;
      switch (m[1]) {
        case 'h2':
          fecharPonto();
          tituloPonto = _semMarcas(dentro);
        case 'p' when m[2]!.contains('class="d"'):
          vigor = pedacosDe(dentro.replaceFirst('Em vigor desde', ''));
        case 'p':
          blocos.add(BlocoTexto(pedacosDe(dentro)));
        case 'ul':
          blocos.add(
            BlocoLista([
              for (final li in RegExp(
                r'<li>(.*?)</li>',
                dotAll: true,
              ).allMatches(dentro))
                pedacosDe(li[1]!),
            ]),
          );
      }
    }
    fecharPonto();
    return DocumentoLegal(
      titulo: _semMarcas(titulo?[1] ?? ''),
      cor: CorCapa.menta,
      vigor: vigor,
      pontos: pontos,
      numerado: false,
    );
  }

  final String titulo;
  final CorCapa cor;

  /// O caminho do Dondo da capa; os Créditos não têm.
  final String? dondo;

  /// «Lê-se em N minutos»; os Créditos não dizem.
  final int? minutos;

  /// A data depois de «Em vigor desde».
  final List<Pedaco> vigor;

  final List<List<Pedaco>> importa;
  final List<PontoLegal> pontos;

  /// Os pontos levam o número grande (os Créditos não).
  final bool numerado;

  /// «Lê-se em 1 minuto», «Lê-se em 4 minutos».
  String? get leSeEm => switch (minutos) {
    null => null,
    1 => 'Lê-se em 1 minuto',
    final n => 'Lê-se em $n minutos',
  };

  /// Todo o texto, como se lê (sem maneiras).
  String get textoTodo => [
    titulo,
    juntar(vigor),
    for (final frase in importa) juntar(frase),
    for (final ponto in pontos) ...[
      ponto.titulo,
      for (final bloco in ponto.blocos) ...bloco.partes.map(juntar),
    ],
  ].join('\n');

  /// Há algum espaço por preencher?
  bool get temPorPreencher => [
    vigor,
    ...importa,
    for (final ponto in pontos)
      for (final bloco in ponto.blocos) ...bloco.partes,
  ].any((pedacos) => pedacos.any((p) => p.porPreencher));

  /// O texto de uma frase, com os espaços por preencher entre `[ ]`.
  static String juntar(List<Pedaco> pedacos) =>
      pedacos.map((p) => p.porPreencher ? '[${p.texto}]' : p.texto).join();
}

/// Lê o pouco de HTML que os textos levam (`<a href>`, `<br>`, `<b>`), os
/// espaços por preencher (`[[ASSIM]]`) e, com [marcadores], o que vai a
/// marcador (`*assim*`).
List<Pedaco> pedacosDe(String texto, {bool marcadores = false}) {
  final pedacos = <Pedaco>[];
  var negrito = false;
  var marcado = false;
  String? link;

  void juntar(String bocado, {bool porPreencher = false}) {
    if (bocado.isEmpty) return;
    pedacos.add(
      Pedaco(
        porPreencher ? bocado : _entidades(bocado),
        negrito: negrito,
        link: link,
        marcado: marcado,
        porPreencher: porPreencher,
      ),
    );
  }

  final marca = RegExp(
    marcadores
        ? r'<(/?)(\w+)([^>]*)>|\[\[([^\]]*)\]\]|\*'
        : r'<(/?)(\w+)([^>]*)>|\[\[([^\]]*)\]\]',
  );
  var posicao = 0;
  for (final m in marca.allMatches(texto)) {
    juntar(texto.substring(posicao, m.start));
    posicao = m.end;
    if (m[0] == '*') {
      marcado = !marcado;
    } else if (m[4] case final espaco?) {
      juntar(espaco, porPreencher: true);
    } else {
      final fecha = m[1] == '/';
      switch (m[2]!.toLowerCase()) {
        case 'b' || 'strong':
          negrito = !fecha;
        case 'a':
          link = fecha ? null : RegExp(r'href="([^"]*)"').firstMatch(m[3]!)?[1];
        case 'br':
          pedacos.add(
            Pedaco('\n', negrito: negrito, link: link, marcado: marcado),
          );
      }
    }
  }
  juntar(texto.substring(posicao));
  return _aparar(pedacos);
}

/// O texto sem marcas de HTML (para os títulos).
String _semMarcas(String html) =>
    _entidades(html.replaceAll(RegExp(r'<[^>]*>'), '')).trim();

/// As entidades que os textos usam, e os espaços seguidos.
String _entidades(String html) => html
    .replaceAll(RegExp(r'\s+'), ' ')
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&amp;', '&');

/// Tira os espaços do princípio e do fim, e os que ficam junto a `<br>`.
List<Pedaco> _aparar(List<Pedaco> pedacos) {
  Pedaco com(Pedaco p, String texto) => Pedaco(
    texto,
    negrito: p.negrito,
    link: p.link,
    marcado: p.marcado,
    porPreencher: p.porPreencher,
  );
  final limpos = <Pedaco>[];
  for (final (i, p) in pedacos.indexed) {
    if (p.porPreencher) {
      limpos.add(p);
      continue;
    }
    var texto = p.texto;
    final antesQuebra = i + 1 < pedacos.length && pedacos[i + 1].texto == '\n';
    final depoisQuebra = i > 0 && pedacos[i - 1].texto == '\n';
    if (i == 0 || depoisQuebra) texto = texto.trimLeft();
    if (i == pedacos.length - 1 || antesQuebra) texto = texto.trimRight();
    if (texto.isNotEmpty) limpos.add(com(p, texto));
  }
  return limpos;
}

/// Os quatro textos de `textos.json`, pelo `id`, lidos uma vez.
final textosLegaisProvider = FutureProvider<Map<String, DocumentoLegal>>((
  ref,
) async {
  final lista = jsonDecode(
    await comEspera(rootBundle.loadString(TextoLegal.ficheiroTextos)),
  ) as List;
  return {
    for (final texto in lista.cast<Map<String, Object?>>())
      texto['id']! as String: DocumentoLegal.doJson(texto),
  };
}, retry: (_, _) => null);

/// Um texto legal: dos quatro do JSON, ou os Créditos da página.
final textoLegalProvider = FutureProvider.family<DocumentoLegal, TextoLegal>((
  ref,
  texto,
) async {
  if (texto == TextoLegal.creditos) {
    return DocumentoLegal.doHtml(
      await comEspera(rootBundle.loadString(TextoLegal.ficheiroCreditos)),
    );
  }
  final todos = await ref.watch(textosLegaisProvider.future);
  return todos[texto.nome] ??
      (throw StateError('Falta o texto «${texto.nome}» em textos.json.'));
}, retry: (_, _) => null);
