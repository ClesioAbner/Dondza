import 'package:flutter/widgets.dart';

import '../cores_tema.dart';
import '../letra.dart';
import '../medidas.dart';

/// O balão branco do que o Dondo diz, com o bico à esquerda, virado para
/// ele.
class BalaoFala extends StatelessWidget {
  const BalaoFala(this.texto, {super.key});

  final String texto;

  static TextStyle _estilo(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.28,
    letterSpacing: -0.2,
    color: context.cores.texto,
  );

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: context.cores.cartao,
        shape: const _FormaBalao(),
        shadows: Sombra.cartao,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(texto, style: _estilo(context)),
      ),
    );
  }
}

/// Um rectângulo de cantos de 24 com o bico a sair 14 do lado esquerdo.
class _FormaBalao extends ShapeBorder {
  const _FormaBalao();

  static const _raio = Radius.circular(24);

  /// O bico: a ponta 14 para fora, a 61 do cimo, com 24 de base.
  static const _bico = 14.0;
  static const _alturaBico = 61.0;
  static const _baseBico = 12.0;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    // Num balão baixo (uma linha), o bico vai para o meio.
    final y = rect.top + (_alturaBico.clamp(0, rect.height / 2));
    final bico = Path()
      ..moveTo(rect.left + 1, y - _baseBico)
      ..quadraticBezierTo(rect.left - 4, y - 2, rect.left - _bico, y)
      ..quadraticBezierTo(rect.left - 4, y + 4, rect.left + 1, y + _baseBico)
      ..close();
    return Path.combine(
      PathOperation.union,
      Path()..addRRect(RRect.fromRectAndRadius(rect, _raio)),
      bico,
    );
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;
}
