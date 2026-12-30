import 'package:material_ui/material_ui.dart';

import '../../../core/definicoes/definicoes.dart';
import '../../../design/design.dart';

/// O grupo «Tema» das Definições (`2-definicoes-claro`): três miniaturas
/// da app (Claro, Escuro, Automático) num cartão. A escolhida tem o anel
/// verde, o visto e o nome a negrito (o estado nunca fica só na cor).
class GrupoTema extends StatelessWidget {
  const GrupoTema({super.key, required this.tema, required this.onEscolher});

  final EscolhaTema tema;
  final ValueChanged<EscolhaTema> onEscolher;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TituloGrupo('Tema'),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
          decoration: BoxDecoration(
            color: context.cores.cartao,
            borderRadius: BorderRadius.circular(Raio.cartao),
            boxShadow: Sombra.suave,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final cada in EscolhaTema.values)
                Expanded(
                  child: _Opcao(
                    tema: cada,
                    escolhida: cada == tema,
                    onTap: () => onEscolher(cada),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Opcao extends StatelessWidget {
  const _Opcao({
    required this.tema,
    required this.escolhida,
    required this.onTap,
  });

  final EscolhaTema tema;
  final bool escolhida;
  final VoidCallback onTap;

  /// O anel: 3 de traço e 2 de folga à volta da miniatura.
  static const _anel = 3.0;
  static const _folga = 2.0;
  static const _raio = 14.0;
  static const _visto = 22.0;

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    return Tocavel(
      onTap: onTap,
      escolhido: escolhida,
      rotulo: 'Tema ${tema.texto.toLowerCase()}',
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.all(_anel + _folga),
                decoration: escolhida
                    ? BoxDecoration(
                        border: Border.all(color: cores.verde, width: _anel),
                        borderRadius: BorderRadius.circular(
                          _raio + _anel + _folga,
                        ),
                      )
                    : null,
                child: AspectRatio(
                  aspectRatio: 93 / 71,
                  child: CustomPaint(
                    painter: _Miniatura(tema, contorno: cores.contorno),
                  ),
                ),
              ),
              if (escolhida)
                Positioned(
                  right: -4,
                  bottom: -4,
                  child: Container(
                    width: _visto,
                    height: _visto,
                    decoration: BoxDecoration(
                      color: Cor.verde,
                      shape: BoxShape.circle,
                      border: Border.all(color: cores.cartao, width: 2),
                    ),
                    child: const Center(
                      child: Icone(
                        Icones.certo,
                        cor: CorExtra.branco,
                        tamanho: 13,
                        espessura: 3,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            tema.texto,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.letra.opcao.copyWith(
              fontSize: 15,
              fontWeight: escolhida ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Uma app em pequeno: o ponto e o título, o cartão verde com o ponto
/// laranja e uma linha por baixo. «Automático» é meio claro, meio escuro,
/// cortado na diagonal.
class _Miniatura extends CustomPainter {
  const _Miniatura(this.tema, {required this.contorno});

  final EscolhaTema tema;
  final Color contorno;

  static const _raio = Radius.circular(14);

  @override
  void paint(Canvas canvas, Size size) {
    final caixa = RRect.fromRectAndRadius(Offset.zero & size, _raio);
    canvas.save();
    canvas.clipRRect(caixa);
    switch (tema) {
      case EscolhaTema.claro:
        _app(canvas, size, CoresDondza.claro);
      case EscolhaTema.escuro:
        _app(canvas, size, CoresDondza.escuro);
      case EscolhaTema.automatico:
        _app(canvas, size, CoresDondza.claro);
        // A metade escura: do topo a 76 % até ao fundo a 24 %.
        canvas.clipPath(
          Path()
            ..moveTo(size.width * .76, 0)
            ..lineTo(size.width, 0)
            ..lineTo(size.width, size.height)
            ..lineTo(size.width * .24, size.height)
            ..close(),
        );
        _app(canvas, size, CoresDondza.escuro);
    }
    canvas.restore();
    // O escuro já se vê no cartão; o claro (e o automático) leva contorno.
    if (tema != EscolhaTema.escuro) {
      canvas.drawRRect(
        caixa.deflate(.75),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = contorno,
      );
    }
  }

  /// A app desenhada nas medidas de uma miniatura de 93 × 71.
  void _app(Canvas canvas, Size size, CoresDondza cores) {
    final k = size.width / 93;
    Rect r(double x, double y, double l, double a) =>
        Rect.fromLTWH(x * k, y * k, l * k, a * k);
    void barra(Rect rect, Color cor) => canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(rect.height / 2)),
      Paint()..color = cor,
    );

    final claro = !cores.temaEscuro;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = claro ? cores.menta : cores.fundo,
    );
    // O ponto e o título.
    canvas.drawCircle(
      Offset(14 * k, 13.5 * k),
      4.5 * k,
      Paint()..color = cores.textoApagado,
    );
    barra(r(23.5, 11, 32, 5), cores.texto);
    // O cartão verde, com a linha branca e o ponto laranja.
    canvas.drawRRect(
      RRect.fromRectAndRadius(r(9, 24, 75, 23.5), Radius.circular(6 * k)),
      Paint()..color = Cor.verde,
    );
    barra(r(16, 33, 24, 4), CorExtra.branco);
    canvas.drawCircle(
      Offset(70.5 * k, 35.5 * k),
      6.5 * k,
      Paint()..color = Cor.laranja,
    );
    // A linha de baixo: o traço verde e o texto cinzento.
    canvas.drawRRect(
      RRect.fromRectAndRadius(r(9, 53, 75, 11.5), Radius.circular(3 * k)),
      Paint()..color = cores.cartao,
    );
    canvas.drawRect(r(9, 53, 3.5, 11.5), Paint()..color = Cor.verde);
    barra(r(18.5, 57, 26.5, 3.5), cores.textoApagado);
  }

  @override
  bool shouldRepaint(_Miniatura antigo) =>
      antigo.tema != tema || antigo.contorno != contorno;
}
