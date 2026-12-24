import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/imagens.dart';
import '../../design/design.dart';
import 'acoes_conta.dart';

/// APreparar: «Só um momento…» com o Dondo a pensar dentro de um anel que
/// roda. Cria a conta e passa sozinho para o Plano (ou ao tocar).
class EcraAPreparar extends ConsumerStatefulWidget {
  const EcraAPreparar({super.key});

  /// O tempo que o ecrã fica à vista.
  static const espera = Duration(milliseconds: 1600);

  @override
  ConsumerState<EcraAPreparar> createState() => _EstadoAPreparar();
}

class _EstadoAPreparar extends ConsumerState<EcraAPreparar> {
  Timer? _timer;
  bool _feito = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(EcraAPreparar.espera, _seguir);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _seguir() {
    _timer?.cancel();
    if (_feito || !mounted) return;
    _feito = true;
    ref.criarConta();
    context.pushReplacement(Rotas.plano);
  }

  @override
  Widget build(BuildContext context) {
    return EcraPasso(
      onVoltar: () => context.popOrGo(Rotas.dados),
      filhos: [
        Expanded(
          child: Tocavel(
            onTap: _seguir,
            rotulo: 'Só um momento… Estamos a preparar o teu caminho.',
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox.square(
                  dimension: 200,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const CustomPaint(
                        size: Size.square(200),
                        painter: _Anel(),
                      ).rodar(context),
                      Image.asset(
                        Imagens.mascot('pensa'),
                        width: 128,
                        height: 128,
                        fit: BoxFit.contain,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                const TituloEcra('Só um momento…', centrado: true),
                const SizedBox(height: 10),
                const SubtituloEcra(
                  'Estamos a preparar o teu caminho.',
                  centrado: true,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// O anel cinzento com um arco verde (o SVG de 120 dos HTML: raio 54,
/// traço 7, arco de 120).
class _Anel extends CustomPainter {
  const _Anel();

  @override
  void paint(Canvas canvas, Size size) {
    final escala = size.width / 120;
    final raio = 54 * escala;
    final traco = 7 * escala;
    final centro = size.center(Offset.zero);
    final pincel = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = traco;
    canvas.drawCircle(centro, raio, pincel..color = Cor.linha);
    // Um arco de 120 de comprimento num raio de 54: 120 / 54 radianos.
    const arco = 120 / 54;
    canvas.drawArc(
      Rect.fromCircle(center: centro, radius: raio),
      0,
      arco,
      false,
      pincel
        ..color = Cor.verde
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_Anel oldDelegate) => false;
}
