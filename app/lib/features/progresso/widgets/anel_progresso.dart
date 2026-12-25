import 'dart:math' as math;

import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';

/// O anel do Progresso: o número de perguntas ao centro e o verde a encher
/// até à percentagem de respostas certas (`.ring`).
class AnelProgresso extends StatelessWidget {
  const AnelProgresso({
    super.key,
    required this.perguntas,
    required this.fraccao,
  });

  final int perguntas;

  /// De 0 a 1: as respostas certas.
  final double fraccao;

  /// O SVG tem 120 de lado e desenha-se a 164.
  static const _lado = 164.0;
  static const _escala = _lado / 120;
  static const _raio = 52 * _escala;
  static const _espessura = 11 * _escala;

  @override
  Widget build(BuildContext context) {
    final anel = context.semMovimento
        ? _anel(fraccao)
        : Animate(
            delay: Movimento.atrasoAnel,
            effects: [
              CustomEffect(
                duration: Movimento.anel,
                curve: Curves.easeOut,
                builder: (_, t, _) => _anel(fraccao * t),
              ),
            ],
            child: const SizedBox.shrink(),
          );
    return Semantics(
      label: '$perguntas perguntas, ${(fraccao * 100).round()}% certas',
      container: true,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: _lado,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(child: anel),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$perguntas',
                  style: Letra.destaque.copyWith(fontSize: 27),
                ),
                Text('perguntas', style: Letra.apoio.copyWith(fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _anel(double parte) => CustomPaint(painter: _Anel(parte));
}

class _Anel extends CustomPainter {
  const _Anel(this.parte);

  final double parte;

  @override
  void paint(Canvas canvas, Size size) {
    final centro = size.center(Offset.zero);
    final traco = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = AnelProgresso._espessura;
    canvas.drawCircle(
      centro,
      AnelProgresso._raio,
      Paint.from(traco)..color = Cor.linha,
    );
    if (parte <= 0) return;
    canvas.drawArc(
      Rect.fromCircle(center: centro, radius: AnelProgresso._raio),
      -math.pi / 2,
      2 * math.pi * parte.clamp(0, 1),
      false,
      Paint.from(traco)
        ..color = Cor.verde
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_Anel antigo) => antigo.parte != parte;
}
