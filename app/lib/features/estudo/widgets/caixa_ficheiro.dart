import 'package:flutter/widgets.dart';

import '../../../design/design.dart';

/// «Escolher ficheiro» (Enviar): a caixa branca de 136 com contorno verde
/// tracejado, a seta para cima, o título e os ficheiros aceites.
class CaixaFicheiro extends StatelessWidget {
  const CaixaFicheiro({super.key, required this.onTap});

  final VoidCallback onTap;

  /// `height: 132px` mais o contorno de 2 em cima e em baixo (no HTML a
  /// altura não conta o contorno).
  static const _altura = 136.0;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      rotulo: 'Escolher ficheiro. PDF ou DOCX, até 10 MB',
      child: CustomPaint(
        foregroundPainter: const _Tracejado(),
        child: Container(
          height: _altura,
          decoration: BoxDecoration(
            color: CorExtra.branco,
            borderRadius: BorderRadius.circular(Raio.cartao),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icone(Icones.enviar, cor: Cor.verde, tamanho: 30),
              const SizedBox(height: 8),
              const Text('Escolher ficheiro', style: Letra.botao),
              const SizedBox(height: 8),
              Text(
                'PDF ou DOCX, até 10 MB',
                style: Letra.apoio.copyWith(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// O `border: 2px dashed`: traços de 6 e espaços de 4, por dentro da caixa.
class _Tracejado extends CustomPainter {
  const _Tracejado();

  static const _espessura = 2.0;
  static const _traco = 6.0;
  static const _espaco = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final caixa = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(_espessura / 2),
      const Radius.circular(Raio.cartao - _espessura / 2),
    );
    final pincel = Paint()
      ..color = Cor.verde
      ..style = PaintingStyle.stroke
      ..strokeWidth = _espessura;
    for (final contorno in (Path()..addRRect(caixa)).computeMetrics()) {
      for (var d = 0.0; d < contorno.length; d += _traco + _espaco) {
        canvas.drawPath(contorno.extractPath(d, d + _traco), pincel);
      }
    }
  }

  @override
  bool shouldRepaint(_Tracejado oldDelegate) => false;
}
