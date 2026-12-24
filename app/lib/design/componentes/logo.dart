import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../cores.dart';
import '../letra.dart';

/// O símbolo da Dondza: o «D» branco com o degrau verde e o ponto laranja,
/// num quadrado verde de cantos redondos (o SVG dos HTML).
class SimboloDondza extends StatelessWidget {
  const SimboloDondza({super.key, this.tamanho = 36});

  final double tamanho;

  static const _svg =
      '<svg viewBox="0 0 64 64" xmlns="http://www.w3.org/2000/svg">'
      '<rect width="64" height="64" rx="18" fill="#336A4C"/>'
      '<path d="M16 13h15c12 0 21 8 21 19s-9 19-21 19H16z" fill="#FFFFFF"/>'
      '<path d="M22 43h8v-8h8v-8h7" fill="none" stroke="#336A4C" '
      'stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>'
      '<circle cx="26" cy="23" r="4.5" fill="#EA580C"/>'
      '</svg>';

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'DONDZA',
      image: true,
      child: SvgPicture.string(_svg, width: tamanho, height: tamanho),
    );
  }
}

/// A palavra «dondza» em minúsculas, peso 800, -0.045 em.
class PalavraDondza extends StatelessWidget {
  const PalavraDondza({super.key, this.tamanho = 26, this.cor = Cor.texto});

  final double tamanho;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Text(
        'dondza',
        style: Letra.titulo.copyWith(
          fontSize: tamanho,
          letterSpacing: -0.045 * tamanho,
          color: cor,
        ),
      ),
    );
  }
}
