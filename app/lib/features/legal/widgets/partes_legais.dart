import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../documento_legal.dart';

/// As medidas do leitor dos textos legais (pacote `menu-e-termos`).
abstract final class LetraLegal {
  /// «O que mais importa», «Tudo, ponto por ponto»: 15/700 a verde.
  static TextStyle rotulo(BuildContext context) => context.letra.botao.copyWith(
    fontSize: 15,
    height: 1.3,
    color: CoresLegal.de(context).numero,
  );

  /// As frases de «O que mais importa» e o bloco `forte`: 20/700.
  static TextStyle forte(BuildContext context) => context.letra.titulo.copyWith(
    fontSize: 20,
    height: 1.3,
    letterSpacing: -0.5,
  );

  /// `p`: 16,5 com linhas de 25.
  static TextStyle texto(BuildContext context) => context.letra.corpo.copyWith(
    fontSize: 16.5,
    height: 25 / 16.5,
    color: context.cores.texto,
  );

  /// O número grande de cada ponto: 84/800 a verde.
  static TextStyle numero(BuildContext context) =>
      context.letra.tituloAba.copyWith(
        fontSize: 84,
        height: 0.9,
        letterSpacing: -5,
        color: CoresLegal.de(context).numero,
      );

  /// O título de cada ponto: 29/800 (24 nos Créditos, sem número).
  static TextStyle titulo(BuildContext context, {bool numerado = true}) =>
      context.letra.tituloAba.copyWith(
        fontSize: numerado ? 29 : 24,
        height: 1.08,
        letterSpacing: -1.1,
      );
}

/// Uma linha fina entre as linhas de uma lista.
class _Traco extends StatelessWidget {
  const _Traco();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: CoresLegal.de(context).linha,
    child: const SizedBox(height: 1),
  );
}

/// Linhas umas sobre as outras, com uma linha fina entre elas.
class _ComTracos extends StatelessWidget {
  const _ComTracos(this.filhos);

  final List<Widget> filhos;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, filho) in filhos.indexed) ...[
          if (i > 0) const _Traco(),
          filho,
        ],
      ],
    );
  }
}

/// «O que mais importa»: três frases a 20/700, o que está entre
/// asteriscos a marcador.
class ImportaLegal extends StatelessWidget {
  const ImportaLegal(this.frases, {super.key});

  final List<List<Pedaco>> frases;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text('O que mais importa', style: LetraLegal.rotulo(context)),
        ),
        _ComTracos([
          for (final frase in frases)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: TextoMarcado(frase, estilo: LetraLegal.forte(context)),
            ),
        ]),
      ],
    );
  }
}

/// «Tudo, ponto por ponto»: o número a verde e o título; tocar desce até
/// lá.
class IndiceLegal extends StatelessWidget {
  const IndiceLegal({super.key, required this.titulos, required this.onIr});

  final List<String> titulos;
  final ValueChanged<int> onIr;

  @override
  Widget build(BuildContext context) {
    final texto = LetraLegal.texto(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Tudo, ponto por ponto',
            style: LetraLegal.rotulo(context),
          ),
        ),
        const SizedBox(height: 4),
        for (final (i, titulo) in titulos.indexed)
          Tocavel(
            onTap: () => onIr(i),
            rotulo: 'Ir para ${i + 1}, $titulo',
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: Altura.toque),
              child: Row(
                children: [
                  SizedBox(
                    width: 34,
                    child: Text(
                      '${i + 1}',
                      style: texto.copyWith(
                        fontWeight: FontWeight.w800,
                        color: CoresLegal.de(context).numero,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        titulo,
                        style: texto.copyWith(fontWeight: FontWeight.w500),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Um ponto: o número grande e o título, e os blocos por baixo.
class PontoLegalVista extends StatelessWidget {
  const PontoLegalVista({
    super.key,
    required this.ponto,
    required this.numero,
    required this.onLink,
  });

  final PontoLegal ponto;

  /// `null` nos Créditos, que não têm números.
  final int? numero;
  final ValueChanged<String> onLink;

  @override
  Widget build(BuildContext context) {
    final numero = this.numero;
    final titulo = Text(
      ponto.titulo,
      style: LetraLegal.titulo(context, numerado: numero != null),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          label: numero == null ? ponto.titulo : '$numero. ${ponto.titulo}',
          excludeSemantics: true,
          child: numero == null
              ? titulo
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.2,
                      child: Text('$numero', style: LetraLegal.numero(context)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: titulo,
                      ),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 18),
        for (final (i, bloco) in ponto.blocos.indexed) ...[
          if (i > 0) const SizedBox(height: 14),
          BlocoLegalVista(bloco, onLink: onLink),
        ],
      ],
    );
  }
}

/// Um bloco: `p`, `forte`, `linhas` ou `lista`.
class BlocoLegalVista extends StatelessWidget {
  const BlocoLegalVista(this.bloco, {super.key, required this.onLink});

  final BlocoLegal bloco;
  final ValueChanged<String> onLink;

  /// A largura do nome, na primeira coluna de `linhas`.
  static const larguraNome = 114.0;

  @override
  Widget build(BuildContext context) {
    final texto = LetraLegal.texto(context);
    return switch (bloco) {
      BlocoTexto(:final pedacos) => TextoMarcado(
        pedacos,
        estilo: texto,
        onLink: onLink,
      ),
      BlocoForte(:final pedacos) => TextoMarcado(
        [
          for (final p in pedacos)
            Pedaco(
              p.texto,
              negrito: p.negrito,
              link: p.link,
              marcado: true,
              porPreencher: p.porPreencher,
            ),
        ],
        estilo: LetraLegal.forte(context),
        onLink: onLink,
      ),
      BlocoLinhas(:final linhas) => _ComTracos([
        for (final linha in linhas)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: larguraNome,
                  child: TextoMarcado(
                    linha.nome,
                    estilo: texto.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                    onLink: onLink,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextoMarcado(
                    linha.explicacao,
                    estilo: texto.copyWith(
                      color: CoresLegal.de(context).explicacao,
                    ),
                    onLink: onLink,
                  ),
                ),
              ],
            ),
          ),
      ]),
      BlocoLista(:final frases) => _ComTracos([
        for (final frase in frases)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: TextoMarcado(frase, estilo: texto, onLink: onLink),
          ),
      ]),
    };
  }
}
