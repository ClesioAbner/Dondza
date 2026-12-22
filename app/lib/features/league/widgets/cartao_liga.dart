import 'package:material_ui/material_ui.dart';

import '../../../app/aparencia.dart';
import '../../../core/imagens.dart';
import '../domain/classificacao.dart';

/// Cartão do R01: o escudo da liga (76 dp), o nome e quando termina.
class CartaoLiga extends StatelessWidget {
  const CartaoLiga({super.key, required this.league});

  final Liga league;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 12, 16, 12),
      decoration: BoxDecoration(
        color: Cores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(Raios.xxl),
      ),
      child: Row(
        spacing: 14,
        children: [
          const ExcludeSemantics(
            child: Image(image: AssetImage(Imagens.league), width: 76),
          ),
          Expanded(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    league.league,
                    style: Tipografia.title.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    league.summary,
                    style: Tipografia.bodySmall.copyWith(
                      height: 1.35,
                      color: Cores.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
