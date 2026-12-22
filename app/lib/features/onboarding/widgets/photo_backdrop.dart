import 'package:flutter/widgets.dart';

import '../../../app/theme.dart';

/// Foto em ecrã inteiro com as duas sombras do A06: escurece o topo
/// (para a barra de estado e o logótipo) e o fundo (para o texto).
class PhotoBackdrop extends StatelessWidget {
  const PhotoBackdrop({
    super.key,
    required this.image,
    this.alignment = Alignment.center,
  });

  final String image;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          image,
          fit: BoxFit.cover,
          alignment: alignment,
          excludeFromSemantics: true,
        ),
        const Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 200,
          child: _Shade(alphas: [0x99, 0x00]),
        ),
        const Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 470,
          child: _Shade(alphas: [0x00, 0xCC, 0xF2], stops: [0, 0.45, 1]),
        ),
      ],
    );
  }
}

/// Gradiente vertical de `darkOverlay`, com a opacidade (0–255) de cada
/// paragem em [alphas].
class _Shade extends StatelessWidget {
  const _Shade({required this.alphas, this.stops});

  final List<int> alphas;
  final List<double>? stops;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [for (final a in alphas) DzColors.darkOverlay.withAlpha(a)],
          stops: stops,
        ),
      ),
    );
  }
}
