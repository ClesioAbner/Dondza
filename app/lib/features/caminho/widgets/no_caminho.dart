import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../domain/caminho.dart';
import 'geometria_caminho.dart';

/// Um nó do mapa do Caminho: uma lição (1–5) ou o exame (★).
///
/// - Feito: verde com o ✓.
/// - Em curso: laranja, com o anel a alargar (`.halo`).
/// - Bloqueado: cinzento.
///
/// Todos têm a base mais escura dos HTML (`border-bottom:5px`).
class NoCaminho extends StatelessWidget {
  const NoCaminho({
    super.key,
    required this.no,
    required this.estado,
    required this.onTap,
  });

  /// 0–4 as lições, [RegrasCaminho.exame] o exame.
  final int no;
  final EstadoNo estado;

  /// `null` nos bloqueados.
  final VoidCallback? onTap;

  bool get _exame => no == RegrasCaminho.exame;

  /// O `aria-label` dos HTML, com o estado por palavras (não só a cor).
  String get rotulo {
    final nome = _exame ? 'Exame do nível' : 'Lição ${no + 1}';
    return switch (estado) {
      EstadoNo.feito => '$nome, feita',
      EstadoNo.atual => '$nome, a seguir',
      EstadoNo.bloqueado => '$nome, bloqueada',
    };
  }

  @override
  Widget build(BuildContext context) {
    final (fundo, frente) = switch (estado) {
      EstadoNo.feito => (Cor.verde, CorExtra.branco),
      EstadoNo.atual => (Cor.laranja, CorExtra.branco),
      EstadoNo.bloqueado => (CorExtra.noBloqueado, CorExtra.textoNoBloqueado),
    };
    final no = Tocavel(
      onTap: onTap,
      rotulo: rotulo,
      child: CustomPaint(
        painter: _Bola(fundo),
        child: SizedBox.square(
          dimension: GeometriaCaminho.diametroNo,
          child: Center(child: _simbolo(frente)),
        ),
      ),
    );
    if (estado != EstadoNo.atual || context.semMovimento) return no;
    return Stack(clipBehavior: Clip.none, children: [const _Halo(), no]);
  }

  /// O que vai dentro, um pouco acima do centro por causa da base.
  Widget _simbolo(Color cor) {
    final simbolo = switch (estado) {
      EstadoNo.feito => Icone(
        Icones.certo,
        cor: cor,
        tamanho: 20,
        espessura: 3,
      ),
      _ when _exame => Icone(
        Icones.estrela,
        cor: cor,
        tamanho: 22,
        cheio: true,
      ),
      _ => Text(
        '${no + 1}',
        style: Letra.destaque.copyWith(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: cor,
        ),
      ),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: _Bola.base),
      child: simbolo,
    );
  }
}

/// O círculo com a meia-lua escura em baixo.
class _Bola extends CustomPainter {
  const _Bola(this.cor);

  final Color cor;

  /// A largura da base escura.
  static const base = 5.0;

  @override
  void paint(Canvas canvas, Size size) {
    final circulo = Offset.zero & size;
    canvas.drawOval(circulo, Paint()..color = cor);
    // O `border-bottom` num círculo: o que fica entre o círculo e a elipse
    // de dentro, 5 mais baixa.
    final meiaLua = Path.combine(
      PathOperation.difference,
      Path()..addOval(circulo),
      Path()..addOval(Rect.fromLTWH(0, 0, size.width, size.height - base)),
    );
    canvas.drawPath(meiaLua, Paint()..color = CorExtra.baseNo);
  }

  @override
  bool shouldRepaint(_Bola antigo) => antigo.cor != cor;
}

/// `.halo`: um anel laranja que alarga 18 e desaparece, sem parar.
class _Halo extends StatelessWidget {
  const _Halo();

  static const _alcance = 18.0;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Animate(
        onPlay: (controlador) => controlador.repeat(),
        effects: [
          CustomEffect(
            duration: Movimento.halo,
            curve: Curves.easeOut,
            builder: (_, t, filho) => DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Cor.laranja.withValues(alpha: 0.5 * (1 - t)),
                    spreadRadius: _alcance * t,
                  ),
                ],
              ),
              child: filho,
            ),
          ),
        ],
        child: const SizedBox.expand(),
      ),
    );
  }
}
