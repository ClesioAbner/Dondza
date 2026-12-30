import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../cores_tema.dart';
import '../letra.dart';

/// Um número dentro de um anel que se esvazia: o relógio da batalha
/// (`8-batalha`, os segundos que faltam) e a contagem 3, 2, 1 do
/// Encontrámos. O arco laranja é o que falta; o resto é o trilho.
///
/// O leitor de ecrã lê [rotulo] («11 segundos»).
class AnelTempo extends StatelessWidget {
  const AnelTempo({
    super.key,
    required this.valor,
    required this.fraccao,
    required this.rotulo,
    this.tamanho = 52,
    this.espessura = 4,
    this.cor = Cor.laranja,
    this.trilho,
    this.corNumero,
    this.letra = 24,
  });

  final int valor;

  /// De 0 a 1: quanto do anel está cheio.
  final double fraccao;
  final String rotulo;
  final double tamanho;
  final double espessura;
  final Color cor;
  final Color? trilho;
  final Color? corNumero;

  /// O tamanho do número.
  final double letra;

  @override
  Widget build(BuildContext context) {
    final trilho = this.trilho ?? context.cores.esqueleto;
    final corNumero = this.corNumero ?? context.cores.texto;
    return Semantics(
      label: rotulo,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: tamanho,
        child: CustomPaint(
          painter: _Anel(
            fraccao: fraccao.clamp(0, 1),
            espessura: espessura,
            cor: cor,
            trilho: trilho,
          ),
          child: Center(
            child: Text(
              '$valor',
              style: TextStyle(
                fontFamily: Letra.familia,
                fontSize: letra,
                fontWeight: FontWeight.w800,
                height: 1,
                color: corNumero,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Anel extends CustomPainter {
  const _Anel({
    required this.fraccao,
    required this.espessura,
    required this.cor,
    required this.trilho,
  });

  final double fraccao;
  final double espessura;
  final Color cor;
  final Color trilho;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(espessura / 2);
    final traco = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = espessura
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, traco..color = trilho);
    if (fraccao <= 0) return;
    // Começa em cima e anda no sentido dos ponteiros.
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * fraccao,
      false,
      traco..color = cor,
    );
  }

  @override
  bool shouldRepaint(_Anel antigo) =>
      antigo.fraccao != fraccao ||
      antigo.cor != cor ||
      antigo.trilho != trilho ||
      antigo.espessura != espessura;
}
