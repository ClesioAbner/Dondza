import 'package:flutter/widgets.dart';

import '../../../design/design.dart';

/// Uma aula a carregar. O topo do passo (a seta e os três traços) fica; o
/// resto vai em cinzento, nos mesmos sítios:
/// - Percebe: a disciplina, o assunto, o quadro, o Dondo com o balão e o
///   botão;
/// - Experimenta: o nome, o nível, o Dondo, o cartão do aquecimento, a
///   regra e o botão.
class EsqueletoAula extends StatelessWidget {
  const EsqueletoAula({super.key, required this.passo, required this.onVoltar})
    : assert(
        passo == PassoDisciplina.percebe ||
            passo == PassoDisciplina.experimenta,
      );

  final PassoDisciplina passo;
  final VoidCallback onVoltar;

  @override
  Widget build(BuildContext context) {
    final percebe = passo == PassoDisciplina.percebe;
    return ZonaEsqueleto(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Margem.ecra),
            child: TopoDisciplina(passo: passo, onVoltar: onVoltar),
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: percebe ? const _Percebe() : const _Experimenta(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Margem.ecra, 8, Margem.ecra, 8),
            child: Column(
              children: [
                if (!percebe) ...[
                  const Esqueleto.linha(largura: 230, altura: 13),
                  const SizedBox(height: 14),
                ],
                const Esqueleto.botao(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A disciplina, o assunto, o quadro e o Dondo com o balão.
class _Percebe extends StatelessWidget {
  const _Percebe();

  /// O quadro tem 8 de margem dos lados, como no Percebe.
  static const _margemQuadro = 8.0;

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: Margem.ecra),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 6),
              Esqueleto.linha(largura: 96),
              SizedBox(height: 10),
              Esqueleto.linha(largura: 210, altura: 30),
            ],
          ),
        ),
        SizedBox(height: 16),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: _margemQuadro),
          child: Esqueleto(
            altura: QuadroEscola.alturaOmissao,
            raio: Raio.campo,
          ),
        ),
        SizedBox(height: 46),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: Margem.ecra),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Esqueleto(largura: 130, altura: 170, raio: 65),
              SizedBox(width: 24),
              Expanded(child: Esqueleto(altura: 120, raio: Raio.cartao)),
            ],
          ),
        ),
      ],
    );
  }
}

/// O nome, o nível, o Dondo à direita e o cartão do aquecimento.
class _Experimenta extends StatelessWidget {
  const _Experimenta();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: Margem.ecra),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 88,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 4),
                      Esqueleto.linha(largura: 180, altura: 32),
                      SizedBox(height: 12),
                      Esqueleto.linha(largura: 140),
                    ],
                  ),
                ),
                Esqueleto(largura: 96, altura: 88, raio: 44),
              ],
            ),
          ),
          SizedBox(height: 12),
          Esqueleto(altura: 420, raio: Raio.cartaoGrande),
        ],
      ),
    );
  }
}
