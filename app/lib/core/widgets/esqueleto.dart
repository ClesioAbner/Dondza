import 'package:flutter/widgets.dart';

import '../../app/tokens.dart';
import '../movimento.dart';

/// Skeleton: mostra a forma do ecrã enquanto os dados carregam, com um
/// brilho a passar (ciclo de `currentNodePulse`, 1,8 s). Com movimento
/// reduzido fica parado. Para os leitores de ecrã é só «A carregar».
///
/// Uso: `Esqueleto(child: Column(children: [BlocoEsqueleto(...), ...]))`.
class Esqueleto extends StatelessWidget {
  const Esqueleto({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'A carregar',
      container: true,
      child: ExcludeSemantics(
        child: child
            .dzAnimate(context, loop: true)
            .shimmer(
              duration: Movimento.currentNodePulse,
              color: Cores.surfaceContainerLow,
            ),
      ),
    );
  }
}

/// Um bloco cinzento do skeleton (texto, cartão, botão ou avatar).
class BlocoEsqueleto extends StatelessWidget {
  const BlocoEsqueleto({
    super.key,
    this.width,
    required this.height,
    this.radius = Raios.s,
  });

  /// Círculo de [size] dp (avatares, botões redondos).
  const BlocoEsqueleto.circle({super.key, required double size})
    : width = size,
      height = size,
      radius = Raios.pill;

  /// `null` ocupa a largura toda.
  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Cores.surfaceContainer,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Linha de lista: avatar, duas linhas de texto e um valor à direita
/// (batalhas, rankings, amigos).
class LinhaEsqueleto extends StatelessWidget {
  const LinhaEsqueleto({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 64,
      child: Row(
        spacing: 12,
        children: [
          BlocoEsqueleto.circle(size: Tamanhos.touchMin),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                BlocoEsqueleto(width: 140, height: 14),
                BlocoEsqueleto(width: 90, height: 12),
              ],
            ),
          ),
          BlocoEsqueleto(width: 40, height: 14),
        ],
      ),
    );
  }
}

/// Uma lista de [rows] linhas, já com o brilho.
class ListaEsqueleto extends StatelessWidget {
  const ListaEsqueleto({super.key, this.rows = 5, this.header = false});

  final int rows;

  /// Um cartão grande por cima da lista (ex.: números do K01, cartão da
  /// liga no R01).
  final bool header;

  @override
  Widget build(BuildContext context) {
    return Esqueleto(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (header) ...[
            const BlocoEsqueleto(height: 76, radius: Raios.xl),
            const SizedBox(height: Espacos.m),
          ],
          for (var i = 0; i < rows; i++) const LinhaEsqueleto(),
        ],
      ),
    );
  }
}

/// Página de cartões (J01, Perfil): título e cartões arredondados.
class PaginaEsqueleto extends StatelessWidget {
  const PaginaEsqueleto({super.key, this.cards = const [180, 110, 96, 96]});

  /// Altura de cada cartão, de cima para baixo.
  final List<double> cards;

  @override
  Widget build(BuildContext context) {
    return Esqueleto(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Espacos.m,
        children: [
          const Row(
            children: [
              BlocoEsqueleto(width: 160, height: 28),
              Spacer(),
              BlocoEsqueleto.circle(size: Tamanhos.touchMin),
            ],
          ),
          const SizedBox(height: 4),
          for (final height in cards)
            BlocoEsqueleto(height: height, radius: Raios.xl),
        ],
      ),
    );
  }
}
