import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Os cinco textos de `assets/legal/`, os mesmos da página da internet
/// (`paginas/legal/`): vão dentro da app para se lerem sem internet.
enum TextoLegal {
  privacidade('Política de privacidade', 'privacidade'),
  termos('Termos de uso', 'termos'),
  regras('Regras para jogar com os outros', 'regras-da-comunidade'),
  encarregados('Para o encarregado de educação', 'encarregados'),
  creditos('Créditos e licenças', 'creditos');

  const TextoLegal(this.titulo, this.nome);

  /// Como aparece na lista de «Privacidade e termos».
  final String titulo;

  /// O nome do ficheiro, sem `.html` (e o fim do caminho na app).
  final String nome;

  String get ficheiro => 'assets/legal/$nome.html';

  /// O texto de um link relativo (`termos.html`); `null` se não é nosso.
  static TextoLegal? doLink(String endereco) => values
      .where((t) => endereco == '${t.nome}.html' || endereco == t.nome)
      .firstOrNull;

  /// O texto do fim de um caminho (`/legal/termos`); a Política se não há.
  static TextoLegal doNome(String? nome) => doLink(nome ?? '') ?? privacidade;
}

/// Um bocado de um parágrafo: texto simples, a negrito, ou um link.
@immutable
class Pedaco {
  const Pedaco(this.texto, {this.negrito = false, this.link});

  final String texto;
  final bool negrito;
  final String? link;
}

/// Um parágrafo (ou um ponto de lista, lido como parágrafo).
typedef Paragrafo = List<Pedaco>;

/// Uma parte do texto: o título e os parágrafos.
@immutable
class SeccaoLegal {
  const SeccaoLegal(this.titulo, this.paragrafos);

  final String titulo;
  final List<Paragrafo> paragrafos;
}

/// Um texto legal já lido: o título, «Em vigor desde…», o resumo (o que
/// vem antes da primeira parte) e as partes.
@immutable
class DocumentoLegal {
  const DocumentoLegal({
    required this.titulo,
    required this.vigor,
    required this.resumo,
    required this.seccoes,
  });

  /// Lê o pouco de HTML que os textos usam: `h1`, `h2`, `p`, `ul`/`li`,
  /// `b`, `a`, `mark` e `br`. O resto é ignorado.
  factory DocumentoLegal.doHtml(String html) {
    final inicio = html.indexOf('<main>');
    final fim = html.lastIndexOf('</main>');
    final corpo = inicio < 0
        ? html
        : html.substring(inicio + 6, fim < 0 ? html.length : fim);

    var titulo = '';
    var vigor = '';
    final resumo = <Paragrafo>[];
    final seccoes = <SeccaoLegal>[];
    String? tituloSeccao;
    var paragrafos = <Paragrafo>[];

    // O bloco em curso (h1, h2, p ou li) e os seus pedaços.
    String? bloco;
    var classe = '';
    var pedacos = <Pedaco>[];
    var negrito = false;
    String? link;

    void juntar(String texto) {
      if (bloco == null || texto.isEmpty) return;
      pedacos.add(Pedaco(texto, negrito: negrito, link: link));
    }

    void fecharBloco() {
      final paragrafo = _limpar(pedacos);
      final texto = paragrafo.map((p) => p.texto).join();
      switch (bloco) {
        case 'h1':
          titulo = texto;
        case 'h2':
          if (tituloSeccao != null) {
            seccoes.add(SeccaoLegal(tituloSeccao!, paragrafos));
          }
          tituloSeccao = texto;
          paragrafos = [];
        case 'p' when classe == 'd':
          vigor = texto;
        case 'p' || 'li' when paragrafo.isNotEmpty:
          (tituloSeccao == null ? resumo : paragrafos).add(paragrafo);
      }
      bloco = null;
      pedacos = [];
    }

    final marca = RegExp(r'<(/?)(\w+)([^>]*)>');
    var posicao = 0;
    for (final m in marca.allMatches(corpo)) {
      juntar(_texto(corpo.substring(posicao, m.start)));
      posicao = m.end;
      final fecha = m[1] == '/';
      final nome = m[2]!.toLowerCase();
      switch (nome) {
        case 'h1' || 'h2' || 'p' || 'li':
          if (bloco != null) fecharBloco();
          if (!fecha) {
            bloco = nome;
            classe = RegExp(r'class="([^"]*)"').firstMatch(m[3]!)?[1] ?? '';
          }
        case 'b' || 'strong':
          negrito = !fecha;
        case 'a':
          link = fecha ? null : RegExp(r'href="([^"]*)"').firstMatch(m[3]!)?[1];
        case 'br':
          juntar(' ');
      }
    }
    juntar(_texto(corpo.substring(posicao)));
    if (bloco != null) fecharBloco();
    if (tituloSeccao != null) {
      seccoes.add(SeccaoLegal(tituloSeccao!, paragrafos));
    }
    return DocumentoLegal(
      titulo: titulo,
      vigor: vigor,
      resumo: resumo,
      seccoes: seccoes,
    );
  }

  final String titulo;
  final String vigor;
  final List<Paragrafo> resumo;
  final List<SeccaoLegal> seccoes;

  /// Todo o texto, para procurar espaços por preencher (`[`).
  String get textoTodo => [
    titulo,
    vigor,
    for (final p in resumo) ...p.map((x) => x.texto),
    for (final s in seccoes) ...[
      s.titulo,
      for (final p in s.paragrafos) ...p.map((x) => x.texto),
    ],
  ].join('\n');

  /// As entidades que os textos usam, e os espaços seguidos.
  static String _texto(String html) => html
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&amp;', '&')
      .replaceAll(RegExp(r'\s+'), ' ');

  /// Tira os espaços do princípio e do fim do parágrafo.
  static Paragrafo _limpar(List<Pedaco> pedacos) {
    final limpos = [...pedacos];
    while (limpos.isNotEmpty && limpos.first.texto.trim().isEmpty) {
      limpos.removeAt(0);
    }
    while (limpos.isNotEmpty && limpos.last.texto.trim().isEmpty) {
      limpos.removeLast();
    }
    if (limpos.isEmpty) return limpos;
    Pedaco com(Pedaco p, String texto) =>
        Pedaco(texto, negrito: p.negrito, link: p.link);
    limpos[0] = com(limpos.first, limpos.first.texto.trimLeft());
    limpos[limpos.length - 1] = com(limpos.last, limpos.last.texto.trimRight());
    return limpos;
  }
}

/// Um texto legal, lido do ficheiro uma vez.
final textoLegalProvider = FutureProvider.family<DocumentoLegal, TextoLegal>(
  (ref, texto) async =>
      DocumentoLegal.doHtml(await rootBundle.loadString(texto.ficheiro)),
  retry: (_, _) => null,
);
