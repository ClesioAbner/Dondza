import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../design/design.dart';

/// Uma folha de apontamentos desenhada: o título verde, as linhas
/// cinzentas e uma linha marcada a laranja. É a miniatura dos documentos
/// (Estudar, Nova sessão), a da folha Enviar e as folhas do cartão verde.
///
/// Desenhada com [CustomPaint], cresce sem perder a forma: a altura é
/// sempre 4/3 da [largura].
class Apontamentos extends StatelessWidget {
  const Apontamentos({super.key, required this.largura, this.linhas = 6});

  final double largura;

  /// As linhas de texto, sem contar o título.
  final int linhas;

  /// A altura sobre a largura (a miniatura de 40 × 53).
  static const proporcao = 4 / 3;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: largura,
        height: largura * proporcao,
        decoration: BoxDecoration(
          color: context.cores.cartao,
          borderRadius: BorderRadius.circular(largura * 0.07),
          border: Border.all(color: context.cores.linhaApontamentos),
          boxShadow: Sombra.suave,
        ),
        child: CustomPaint(painter: _Linhas(cores: context.cores, linhas)),
      ),
    );
  }
}

class _Linhas extends CustomPainter {
  const _Linhas(this.linhas, {required this.cores});

  /// As cores do tema (claro ou escuro).
  final CoresDondza cores;

  final int linhas;

  /// A largura de cada linha, à vez; a terceira é a marcada.
  static const _larguras = [0.78, 0.72, 0.84, 0.5, 0.74, 0.62, 0.8, 0.56];
  static const _marcada = 2;

  @override
  void paint(Canvas canvas, Size size) {
    final margem = size.width * 0.14;
    final util = size.width - 2 * margem;
    final grossura = size.height * 0.022;
    final passo = size.height * 0.075;
    final pincel = Paint()..strokeCap = StrokeCap.round;

    void linha(double y, double fraccao, Color cor, double espessura) {
      pincel
        ..color = cor
        ..strokeWidth = espessura;
      canvas.drawLine(
        Offset(margem + espessura / 2, y),
        Offset(margem + util * fraccao - espessura / 2, y),
        pincel,
      );
    }

    var y = size.height * 0.11;
    linha(y, 0.45, Cor.verde, grossura * 2.2);
    y += passo * 1.4;
    for (var i = 0; i < linhas; i++) {
      final marcada = i == _marcada;
      linha(
        y,
        _larguras[i % _larguras.length],
        marcada ? cores.marcador : cores.linhaApontamentos,
        marcada ? grossura * 2.2 : grossura,
      );
      y += passo;
    }
  }

  @override
  bool shouldRepaint(_Linhas antes) =>
      antes.cores != cores || antes.linhas != linhas;
}

/// O anel da percentagem certa da última sessão (Estudar): o traço verde
/// sobre o menta e o número ao meio.
class AnelPercentagem extends StatelessWidget {
  const AnelPercentagem(this.percentagem, {super.key});

  final int percentagem;

  static const _tamanho = 40.0;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$percentagem% certas',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: _tamanho,
        child: CustomPaint(
          painter: _Anel(cores: context.cores, percentagem / 100),
          child: Center(
            child: Text(
              '$percentagem',
              maxLines: 1,
              textScaler: TextScaler.noScaling,
              style: context.letra.contador.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Anel extends CustomPainter {
  const _Anel(this.fraccao, {required this.cores});

  /// As cores do tema (claro ou escuro).
  final CoresDondza cores;

  final double fraccao;

  static const _espessura = 4.5;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(_espessura / 2);
    final pincel = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _espessura
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * math.pi, false, pincel..color = cores.menta);
    if (fraccao <= 0) return;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * fraccao.clamp(0, 1),
      false,
      pincel..color = Cor.verde,
    );
  }

  @override
  bool shouldRepaint(_Anel antes) =>
      antes.cores != cores || antes.fraccao != fraccao;
}
