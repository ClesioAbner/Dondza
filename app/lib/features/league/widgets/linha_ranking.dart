import 'package:material_ui/material_ui.dart';

import '../../../app/aparencia.dart';
import '../../../core/imagens.dart';
import '../../../core/numeros.dart';
import '../../../core/widgets/componentes.dart';
import '../domain/classificacao.dart';

/// Linha de 52 dp do R01: lugar, foto (ou inicial), nome, seta para cima
/// se está a subir e os pontos. A própria pessoa fica em verde-claro.
class LinhaRanking extends StatelessWidget {
  const LinhaRanking({
    super.key,
    required this.position,
    required this.place,
    required this.label,
    required this.rising,
    this.showPhoto = true,
  });

  /// 1, 2, 3…
  final int position;
  final Lugar place;

  /// Nome mostrado (ex.: «Ana (tu)»).
  final String label;

  /// Está na zona de subida: seta verde ao lado dos pontos.
  final bool rising;

  /// Na classificação das escolas não há fotos.
  final bool showPhoto;

  @override
  Widget build(BuildContext context) {
    final podium = position <= 3;
    final text = Tipografia.body.copyWith(
      height: 1.2,
      fontWeight: FontWeight.w500,
    );
    final points = Numeros.milhares(place.points);
    final row = Row(
      spacing: 12,
      children: [
        SizedBox(
          width: 20,
          child: Text(
            '$position',
            style: Tipografia.body.copyWith(
              fontSize: 14,
              height: 1.2,
              fontWeight: podium ? FontWeight.w500 : FontWeight.w400,
              color: podium ? Cores.primary : Cores.onSurfaceVariant,
            ),
          ),
        ),
        if (showPhoto)
          Avatar(
            size: 36,
            photo: switch (place.photo) {
              final photo? => Imagens.photo(photo),
              null => null,
            },
            initials: place.name.characters.first.toUpperCase(),
          ),
        Expanded(child: Text(label, style: text)),
        if (rising)
          const RotatedBox(
            quarterTurns: 3,
            child: Icone(
              Icones.chevronRight,
              size: 14,
              color: Cores.primary,
              strokeWidth: 2.6,
            ),
          ),
        Text(points, style: text),
      ],
    );
    return Semantics(
      label:
          '$position.º lugar, $label, $points pontos'
          '${rising ? ', a subir' : ''}',
      excludeSemantics: true,
      child: place.me
          ? SizedBox(
              height: 52,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // O fundo verde sai 10 dp para cada lado, como no HTML.
                  Positioned.fill(
                    left: -10,
                    right: -10,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Cores.secondaryContainer,
                        borderRadius: BorderRadius.circular(Raios.m),
                      ),
                    ),
                  ),
                  Positioned.fill(child: row),
                ],
              ),
            )
          : Container(
              height: 52 + 1,
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Cores.divider)),
              ),
              child: row,
            ),
    );
  }
}

/// Linha tracejada «SOBEM PARA DIAMANTE» (28 dp) entre quem sobe e o resto.
class LinhaSubida extends StatelessWidget {
  const LinhaSubida({super.key, required this.nextLeague});

  final String nextLeague;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 28,
      child: Row(
        spacing: 8,
        children: [
          const Expanded(child: _Tracejado()),
          Text(
            'SOBEM PARA ${nextLeague.toUpperCase()}',
            style: Tipografia.label.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              letterSpacing: 1.1,
              color: Cores.primary,
            ),
          ),
          const Expanded(child: _Tracejado()),
        ],
      ),
    );
  }
}

class _Tracejado extends StatelessWidget {
  const _Tracejado();

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(size: Size(double.infinity, 1), painter: _Traco());
  }
}

/// Traço de 1 dp em tracejado (3 dp cheio, 3 dp vazio).
class _Traco extends CustomPainter {
  const _Traco();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Cores.primary
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 6) {
      canvas.drawLine(Offset(x, 0.5), Offset(x + 3, 0.5), paint);
    }
  }

  @override
  bool shouldRepaint(_Traco old) => false;
}
