import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../legal/documento_legal.dart';
import '../../legal/texto_legal.dart';

/// Os quatro cartões de `1-privacidade-e-termos`, dois a dois: 150 de
/// altura, raio 24, a cor da capa do texto e o Dondo no canto. A cor e o
/// Dondo vêm de `textos.json`, como na capa que abrem.
class CartoesLegais extends ConsumerWidget {
  const CartoesLegais({super.key, required this.onAbrir});

  final ValueChanged<TextoLegal> onAbrir;

  static const _entre = 12.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = ref.watch(textosLegaisProvider).value;
    Widget cartao(TextoLegal texto) {
      final documento = textos?[texto.nome];
      return Expanded(
        child: CartaoTextoLegal(
          titulo: texto.titulo,
          cor: documento?.cor ?? CorCapa.menta,
          dondo: documento?.dondo,
          onTap: () => onAbrir(texto),
        ),
      );
    }

    final [privacidade, termos, regras, encarregados] = TextoLegal.comCapa;
    return Column(
      children: [
        Row(
          children: [
            cartao(privacidade),
            const SizedBox(width: _entre),
            cartao(termos),
          ],
        ),
        const SizedBox(height: _entre),
        Row(
          children: [
            cartao(regras),
            const SizedBox(width: _entre),
            cartao(encarregados),
          ],
        ),
      ],
    );
  }
}

/// Um cartão que abre um texto legal: o título a 21/800 em cima e o Dondo
/// em baixo, à direita, cortado pelo canto.
class CartaoTextoLegal extends StatelessWidget {
  const CartaoTextoLegal({
    super.key,
    required this.titulo,
    required this.cor,
    required this.onTap,
    this.dondo,
  });

  final String titulo;
  final CorCapa cor;
  final String? dondo;
  final VoidCallback onTap;

  static const altura = 150.0;
  static const raio = 24.0;
  static const _ladoDondo = 108.0;

  /// A largura do título: parte-se em duas linhas, como no design.
  static const _larguraTitulo = 122.0;

  @override
  Widget build(BuildContext context) {
    final cores = CoresLegal.de(context);
    final dondo = this.dondo;
    return Tocavel(
      onTap: onTap,
      rotulo: titulo,
      child: Container(
        height: altura,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: cores.fundo(cor),
          borderRadius: BorderRadius.circular(raio),
        ),
        child: Stack(
          children: [
            if (dondo != null)
              Positioned(
                right: -8,
                bottom: -16,
                width: _ladoDondo,
                height: _ladoDondo,
                child: Image.asset(dondo, fit: BoxFit.contain),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 0),
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.3,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _larguraTitulo),
                  child: TituloEquilibrado(
                    titulo,
                    cabecalho: false,
                    menor: 16,
                    estilo: context.letra.tituloAba.copyWith(
                      fontSize: 21,
                      height: 1.08,
                      letterSpacing: -0.8,
                      color: cores.letra(cor),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Um cartão pequeno com contorno: o nome a negrito e uma linha
/// cinzenta por baixo (Créditos).
class CartaoContorno extends StatelessWidget {
  const CartaoContorno({
    super.key,
    required this.titulo,
    required this.subtitulo,
    required this.onTap,
  });

  final String titulo;
  final String subtitulo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      rotulo: '$titulo, $subtitulo',
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        decoration: BoxDecoration(
          color: context.cores.cartao,
          borderRadius: BorderRadius.circular(CartaoTextoLegal.raio),
          border: Border.all(color: context.cores.contorno),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              style: context.letra.titulo.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitulo,
              style: context.letra.apoio.copyWith(
                fontSize: 14.5,
                letterSpacing: -0.2,
                color: context.cores.textoSecundario,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
