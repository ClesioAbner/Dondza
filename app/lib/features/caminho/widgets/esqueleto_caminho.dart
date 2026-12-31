import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import 'geometria_caminho.dart';

/// SkCaminho: o Caminho a carregar. A seta (que já volta), o nome da
/// disciplina, os níveis, a estrada com os 6 nós e os nomes dos passos e o
/// botão, nos mesmos sítios do mapa a sério, em cinzento.
class EsqueletoCaminho extends StatelessWidget {
  const EsqueletoCaminho({super.key, required this.onVoltar});

  final VoidCallback onVoltar;

  @override
  Widget build(BuildContext context) {
    return ZonaEsqueleto(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Margem.abas),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                EsqueletoTopo(onVoltar: onVoltar, grande: true),
                const EsqueletoSegmentos(3),
              ],
            ),
          ),
          const Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: FittedBox(fit: BoxFit.scaleDown, child: _Mapa()),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(Margem.ecra, 10, Margem.ecra, 8),
            child: Esqueleto.botao(),
          ),
        ],
      ),
    );
  }
}

/// A estrada e os nós, no tamanho do mapa (o [FittedBox] encolhe-o).
class _Mapa extends StatelessWidget {
  const _Mapa();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: GeometriaCaminho.largura,
      height: GeometriaCaminho.altura,
      child: CustomPaint(
        painter: _Estrada(context.cores.cartao),
        child: Stack(
          children: [
            for (var no = 0; no <= GeometriaCaminho.estrela; no++) ...[
              Positioned.fromRect(
                rect: GeometriaCaminho.no(no),
                child: const Esqueleto.circulo(GeometriaCaminho.diametroNo),
              ),
              if (no < GeometriaCaminho.estrela)
                Positioned.fromRect(
                  rect: GeometriaCaminho.nome(no),
                  child: Align(
                    alignment: GeometriaCaminho.aEsquerda(no)
                        ? Alignment.centerLeft
                        : Alignment.centerRight,
                    child: Esqueleto.linha(
                      largura: Esqueleto.larguraDe(no) * 0.6,
                      altura: 12,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A estrada larga, da cor dos cartões, sem a linha do que já se andou.
class _Estrada extends CustomPainter {
  const _Estrada(this.cor);

  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      GeometriaCaminho.estrada,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 30
        ..color = cor,
    );
  }

  @override
  bool shouldRepaint(_Estrada antiga) => antiga.cor != cor;
}
