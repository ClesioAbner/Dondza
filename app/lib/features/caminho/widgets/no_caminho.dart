import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../domain/caminho.dart';
import 'geometria_caminho.dart';

/// Uma bolinha do caminho: um passo (1–5) ou a estrela do fim do nível.
///
/// - Feito: verde com o visto.
/// - Em curso: laranja com o número, com o anel a alargar.
/// - Fechado: cinzento-verde com o número.
///
/// Todas têm a borda de 5 mais escura em baixo. Com [marcada] (tocou-se
/// num passo fechado), um anel escuro à volta.
class NoCaminho extends StatelessWidget {
  const NoCaminho({
    super.key,
    required this.numero,
    required this.estado,
    required this.onTap,
    this.assunto = '',
    this.marcada = false,
  });

  /// De 1 a 5; `null` é a estrela.
  final int? numero;
  final EstadoNo estado;

  /// O nome do passo («He works»), para o leitor de ecrã.
  final String assunto;

  /// `null` enquanto o Dondo anda.
  final VoidCallback? onTap;
  final bool marcada;

  /// O número, o nome e o estado por palavras (não só a cor).
  String get rotulo {
    final numero = this.numero;
    if (numero == null) {
      return estado == EstadoNo.bloqueado
          ? 'Fim do nível, fechado'
          : 'Fim do nível, feito';
    }
    final nome = assunto.isEmpty ? 'Passo $numero' : 'Passo $numero, $assunto';
    return switch (estado) {
      EstadoNo.feito => '$nome, feito',
      EstadoNo.atual => '$nome, actual',
      EstadoNo.bloqueado => '$nome, fechado',
    };
  }

  /// O anel de quem tocou num fechado: 3 de largura, a 4 da bolinha.
  static const _folgaAnel = 4.0;
  static const _larguraAnel = 3.0;

  @override
  Widget build(BuildContext context) {
    // A estrela do fim acende quando o nível fica feito.
    final (fundo, frente) = switch (estado) {
      EstadoNo.feito when numero != null => (
        context.cores.verdeCheio,
        CorExtra.branco,
      ),
      EstadoNo.bloqueado => (context.cores.apagado, context.cores.textoApagado),
      _ => (Cor.laranja, CorExtra.branco),
    };
    final bola = Tocavel(
      onTap: onTap,
      rotulo: rotulo,
      child: CustomPaint(
        painter: _Bola(fundo),
        child: SizedBox.square(
          dimension: GeometriaCaminho.diametroNo,
          child: Center(child: _simbolo(context, frente)),
        ),
      ),
    );
    final halo = estado == EstadoNo.atual && !context.semMovimento;
    if (!halo && !marcada) return bola;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (halo) const _Halo(),
        if (marcada)
          Positioned.fill(
            left: -_folgaAnel - _larguraAnel,
            top: -_folgaAnel - _larguraAnel,
            right: -_folgaAnel - _larguraAnel,
            bottom: -_folgaAnel - _larguraAnel,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: context.cores.texto,
                    width: _larguraAnel,
                  ),
                ),
              ),
            ),
          ),
        bola,
      ],
    );
  }

  /// O que vai dentro, um pouco acima do centro por causa da borda.
  Widget _simbolo(BuildContext context, Color cor) {
    final numero = this.numero;
    final simbolo = switch (estado) {
      _ when numero == null => Icone(
        Icones.estrela,
        cor: cor,
        tamanho: 22,
        cheio: true,
      ),
      EstadoNo.feito => Icone(
        Icones.certo,
        cor: cor,
        tamanho: 20,
        espessura: 3,
      ),
      _ => Text(
        '$numero',
        style: context.letra.destaque.copyWith(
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

/// O círculo com a borda escura em baixo.
class _Bola extends CustomPainter {
  const _Bola(this.cor);

  final Color cor;

  /// A largura da borda escura.
  static const base = 5.0;

  @override
  void paint(Canvas canvas, Size size) {
    final circulo = Offset.zero & size;
    canvas.drawOval(circulo, Paint()..color = cor);
    // O que fica entre o círculo e a elipse de dentro, 5 mais baixa.
    final borda = Path.combine(
      PathOperation.difference,
      Path()..addOval(circulo),
      Path()..addOval(Rect.fromLTWH(0, 0, size.width, size.height - base)),
    );
    canvas.drawPath(borda, Paint()..color = CorExtra.baseNo);
  }

  @override
  bool shouldRepaint(_Bola antigo) => antigo.cor != cor;
}

/// Um anel laranja que alarga 18 e desaparece, sem parar.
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
