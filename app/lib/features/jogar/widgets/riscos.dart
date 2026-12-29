import 'package:flutter/widgets.dart';

import '../../../design/design.dart';

/// As vitórias em riscos, como se contam num caderno: quatro traços e um
/// quinto a cortá-los. Acima de [maximo], só o número.
class Riscos extends StatelessWidget {
  const Riscos(this.quantos, {super.key, required this.cor});

  final int quantos;
  final Color cor;

  static const maximo = 15;

  static const _altura = 28.0;
  static const _traco = 9.0;
  static const _entreGrupos = 14.0;

  @override
  Widget build(BuildContext context) {
    // «9 ganhas», por baixo, já diz o número ao leitor de ecrã.
    if (quantos > maximo) {
      return ExcludeSemantics(
        child: Text(
          '$quantos',
          style: Letra.tituloAba.copyWith(fontSize: 30, color: cor),
        ),
      );
    }
    final grupos = (quantos / 5).ceil();
    final largura = quantos == 0
        ? 0.0
        : grupos * 4 * _traco + (grupos - 1) * _entreGrupos;
    return ExcludeSemantics(
      child: SizedBox(
        width: largura,
        height: _altura,
        child: CustomPaint(painter: _PintorRiscos(quantos, cor)),
      ),
    );
  }
}

class _PintorRiscos extends CustomPainter {
  const _PintorRiscos(this.quantos, this.cor);

  final int quantos;
  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = cor
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;
    var x = 2.0;
    for (var feitos = 0; feitos < quantos; feitos += 5) {
      final noGrupo = (quantos - feitos).clamp(0, 5);
      final inicio = x;
      for (var i = 0; i < noGrupo && i < 4; i++) {
        // Um pouco inclinados, como à mão.
        canvas.drawLine(Offset(x + 2, 2), Offset(x, size.height - 2), paint);
        x += Riscos._traco;
      }
      if (noGrupo == 5) {
        canvas.drawLine(
          Offset(inicio - 4, size.height * 0.72),
          Offset(x + 2, size.height * 0.28),
          paint,
        );
      }
      x += Riscos._entreGrupos;
    }
  }

  @override
  bool shouldRepaint(_PintorRiscos antigo) =>
      antigo.quantos != quantos || antigo.cor != cor;
}
