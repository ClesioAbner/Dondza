import 'package:material_ui/material_ui.dart';

import '../../../app/aparencia.dart';
import '../../../core/numeros.dart';
import '../domain/classificacao.dart';

/// Pódio do C15 (250 dp): 2.º, 1.º e 3.º lugares lado a lado, com blocos
/// de 130, 180 e 100 dp (120, 170 e 90 no HTML, mais os 10 dp de cima).
/// O 1.º é verde; os outros, cinza-verde.
class PodioTurma extends StatelessWidget {
  const PodioTurma({super.key, required this.top3});

  /// Os três primeiros, por ordem (1.º, 2.º, 3.º).
  final List<Lugar> top3;

  static const _heights = [180.0, 130.0, 100.0];

  @override
  Widget build(BuildContext context) {
    // Ordem no ecrã: 2.º, 1.º, 3.º.
    final order = [1, 0, 2].where((i) => i < top3.length);
    return SizedBox(
      height: 250,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 10,
        children: [
          for (final i in order)
            Expanded(
              child: _Degrau(
                place: top3[i],
                position: i + 1,
                height: _heights[i],
              ),
            ),
        ],
      ),
    );
  }
}

class _Degrau extends StatelessWidget {
  const _Degrau({
    required this.place,
    required this.position,
    required this.height,
  });

  final Lugar place;
  final int position;
  final double height;

  @override
  Widget build(BuildContext context) {
    final first = position == 1;
    final points = Numeros.milhares(place.points);
    return Semantics(
      label: '$position.º lugar, ${place.name}, $points pontos',
      excludeSemantics: true,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            place.name,
            style: Tipografia.bodySmall.copyWith(
              height: 1.2,
              fontWeight: FontWeight.w500,
              color: Cores.onSurface,
            ),
          ),
          Text(
            points,
            style: Tipografia.bodySmall.copyWith(
              fontSize: 12,
              height: 1.2,
              color: Cores.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            height: height,
            padding: const EdgeInsets.only(top: 10),
            alignment: Alignment.topCenter,
            decoration: BoxDecoration(
              color: first ? Cores.primary : Cores.divider,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
            ),
            child: Text(
              '$position',
              style: Tipografia.headline.copyWith(
                fontSize: 26,
                height: 1.2,
                letterSpacing: -0.26,
                color: first ? Cores.onPrimary : Cores.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
