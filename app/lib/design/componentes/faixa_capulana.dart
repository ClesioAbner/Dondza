import 'package:flutter/widgets.dart';

import '../cores.dart';

/// A faixa de capulana: rectângulos de [CorExtra.capulana], lado a lado,
/// até encher a largura. Só se desenha; o leitor de ecrã não a lê.
class FaixaCapulana extends StatelessWidget {
  const FaixaCapulana({super.key, this.altura = 10, this.largura = 14});

  final double altura;

  /// A largura de cada rectângulo.
  final double largura;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: altura,
        width: double.infinity,
        child: CustomPaint(painter: _PintorCapulana(largura)),
      ),
    );
  }
}

class _PintorCapulana extends CustomPainter {
  const _PintorCapulana(this.largura);

  final double largura;

  @override
  void paint(Canvas canvas, Size size) {
    final tinta = Paint();
    const cores = CorExtra.capulana;
    for (var i = 0; i * largura < size.width; i++) {
      tinta.color = cores[i % cores.length];
      canvas.drawRect(
        Rect.fromLTWH(i * largura, 0, largura, size.height),
        tinta,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorCapulana antes) => antes.largura != largura;
}
