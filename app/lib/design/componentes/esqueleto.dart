import 'package:flutter/widgets.dart';

import '../cores_tema.dart';
import '../movimento.dart';

/// Uma peça cinzenta com um brilho a passar, no lugar do que ainda está a
/// carregar (o `.sk` dos HTML: SkCaminho, SkHome, SkPerfil).
class Esqueleto extends StatefulWidget {
  const Esqueleto({
    super.key,
    this.largura,
    required this.altura,
    required this.raio,
  });

  /// `null` ocupa a largura toda.
  final double? largura;
  final double altura;
  final double raio;

  @override
  State<Esqueleto> createState() => _EstadoEsqueleto();
}

class _EstadoEsqueleto extends State<Esqueleto>
    with SingleTickerProviderStateMixin {
  late final _brilho = AnimationController(
    vsync: this,
    duration: Movimento.brilho,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.semMovimento) {
      _brilho.stop();
    } else if (!_brilho.isAnimating) {
      _brilho.repeat();
    }
  }

  @override
  void dispose() {
    _brilho.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _brilho,
      builder: (context, _) => Container(
        width: widget.largura,
        height: widget.altura,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.raio),
          color: context.semMovimento ? context.cores.esqueleto : null,
          gradient: context.semMovimento
              ? null
              : LinearGradient(
                  // A imagem do gradiente tem o dobro da largura
                  // (`background-size:200%`) e passa da esquerda para a
                  // direita.
                  begin: Alignment.centerLeft,
                  end: const Alignment(3, 0),
                  colors: [
                    context.cores.esqueleto,
                    context.cores.brilhoEsqueleto,
                    context.cores.esqueleto,
                  ],
                  stops: const [0.4, 0.5, 0.6],
                  transform: _Deslizar(_brilho.value),
                ),
        ),
      ),
    );
  }
}

/// Leva o gradiente de uma largura à esquerda até uma à direita.
class _Deslizar extends GradientTransform {
  const _Deslizar(this.fase);

  final double fase;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * (2 * fase - 1), 0, 0);
}
