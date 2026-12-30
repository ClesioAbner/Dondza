import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design/design.dart';
import '../controlador_mundo.dart';

/// O contorno de uma zona (as províncias dela, ou o continente), cheio de
/// [cor] e ajustado ao quadrado de [lado]. Decorativo.
class ContornoZona extends ConsumerWidget {
  const ContornoZona(
    this.zona, {
    super.key,
    required this.cor,
    required this.lado,
  });

  /// O id da zona: `maputo`, `africa`…
  final String zona;
  final Color cor;
  final double lado;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final caminho = ref.watch(contornosZonasProvider).value?[zona];
    return SizedBox.square(
      dimension: lado,
      child: caminho == null
          ? null
          : CustomPaint(painter: PintorContorno(caminho, cor: cor)),
    );
  }
}

/// Pinta [caminho] cheio, centrado e ajustado ao tamanho que tiver.
class PintorContorno extends CustomPainter {
  PintorContorno(this.caminho, {required this.cor, this.ponto = false});

  final Path caminho;
  final Color cor;

  /// Um ponto branco ao meio (a cidade de Maputo, nos carimbos antigos).
  final bool ponto;

  @override
  void paint(Canvas canvas, Size size) {
    final caixa = caminho.getBounds();
    if (caixa.isEmpty) return;
    final escala = math.min(
      size.width / caixa.width,
      size.height / caixa.height,
    );
    canvas
      ..save()
      ..translate(
        (size.width - caixa.width * escala) / 2,
        (size.height - caixa.height * escala) / 2,
      )
      ..scale(escala)
      ..translate(-caixa.left, -caixa.top)
      ..drawPath(caminho, Paint()..color = cor)
      ..restore();
    if (ponto) {
      final centro = size.center(Offset.zero);
      canvas
        ..drawCircle(
          centro,
          size.shortestSide * 0.09,
          Paint()..color = CorExtra.branco,
        )
        ..drawCircle(centro, size.shortestSide * 0.05, Paint()..color = cor);
    }
  }

  @override
  bool shouldRepaint(PintorContorno antigo) =>
      antigo.caminho != caminho || antigo.cor != cor || antigo.ponto != ponto;
}

/// O anel de uma zona: um bocado por lugar, laranja os feitos e cinzento
/// os outros, com o contorno da zona ao meio (verde quando já há um
/// feito). Com [pintarUltimo], o último feito pinta-se em 400 ms
/// (`5-lugar-feito`).
class AnelZona extends StatelessWidget {
  const AnelZona({
    super.key,
    required this.zona,
    required this.lugares,
    required this.feitos,
    this.lado = 64,
    this.pintarUltimo = false,
  });

  final String zona;
  final int lugares;
  final int feitos;
  final double lado;
  final bool pintarUltimo;

  static const _pintar = Duration(milliseconds: 400);

  @override
  Widget build(BuildContext context) {
    final animar = pintarUltimo && feitos > 0 && !context.semMovimento;
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: animar ? 0 : 1, end: 1),
        duration: animar ? _pintar : Duration.zero,
        curve: Curves.easeOutCubic,
        builder: (context, avanco, filho) => CustomPaint(
          painter: _Anel(
            cores: context.cores,
            lugares: lugares,
            feitos: feitos,
            ultimo: pintarUltimo ? avanco : 1,
            espessura: lado * 0.085,
          ),
          child: filho,
        ),
        child: SizedBox.square(
          dimension: lado,
          child: Center(
            child: ContornoZona(
              zona,
              cor: feitos > 0 ? context.cores.verde : context.cores.linha,
              lado: lado * 0.5,
            ),
          ),
        ),
      ),
    );
  }
}

class _Anel extends CustomPainter {
  _Anel({
    required this.cores,
    required this.lugares,
    required this.feitos,
    required this.ultimo,
    required this.espessura,
  });

  /// As cores do tema (claro ou escuro).
  final CoresDondza cores;

  final int lugares;
  final int feitos;

  /// Quanto do último feito já está pintado, de 0 a 1.
  final double ultimo;
  final double espessura;

  @override
  void paint(Canvas canvas, Size size) {
    if (lugares <= 0) return;
    final caixa = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: (size.shortestSide - espessura) / 2,
    );
    final traco = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = espessura
      ..strokeCap = StrokeCap.round;
    // A folga entre bocados conta com as pontas redondas.
    final folga = espessura * 1.9 / caixa.width * 2;
    final passo = 2 * math.pi / lugares;
    final arco = lugares == 1 ? 2 * math.pi : passo - folga;
    for (var i = 0; i < lugares; i++) {
      final inicio = -math.pi / 2 + i * passo + (lugares == 1 ? 0 : folga / 2);
      canvas.drawArc(caixa, inicio, arco, false, traco..color = cores.linha);
      if (i >= feitos) continue;
      final parte = i == feitos - 1 ? ultimo : 1.0;
      if (parte <= 0) continue;
      canvas.drawArc(
        caixa,
        inicio,
        arco * parte,
        false,
        traco..color = Cor.laranja,
      );
    }
  }

  @override
  bool shouldRepaint(_Anel antigo) =>
      antigo.cores != cores ||
      antigo.lugares != lugares ||
      antigo.feitos != feitos ||
      antigo.ultimo != ultimo ||
      antigo.espessura != espessura;
}
