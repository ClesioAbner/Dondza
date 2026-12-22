import 'package:material_ui/material_ui.dart';

import '../../../app/aparencia.dart';
import '../../../core/imagens.dart';
import '../../../core/widgets/componentes.dart';

/// Cartão verde de 196 dp do J01: «Ganha à tua turma» e o botão branco
/// «Jogar agora», com as espadas à direita.
class CartaoBatalha extends StatelessWidget {
  const CartaoBatalha({
    super.key,
    required this.rounds,
    required this.seconds,
    required this.onPlay,
  });

  final int rounds;
  final int seconds;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 196,
      decoration: BoxDecoration(
        color: Cores.primary,
        borderRadius: BorderRadius.circular(28),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -6,
            top: 22,
            child: Image.asset(Imagens.battle, width: 136, height: 136),
          ),
          Positioned(
            left: 20,
            top: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Text(
                  'BATALHA 1 CONTRA 1',
                  style: Tipografia.label.copyWith(
                    fontWeight: FontWeight.w500,
                    letterSpacing: 1.44,
                    height: 1.2,
                    color: Cores.secondaryContainer,
                  ),
                ),
                SizedBox(
                  width: 190,
                  child: Semantics(
                    header: true,
                    child: Text(
                      'Ganha à tua turma',
                      style: Tipografia.headline.copyWith(
                        fontSize: 26,
                        height: 1.1,
                        letterSpacing: -0.26,
                        color: Cores.onPrimary,
                      ),
                    ),
                  ),
                ),
                Text(
                  '$rounds perguntas, $seconds segundos cada',
                  style: Tipografia.bodySmall.copyWith(
                    height: 1.2,
                    color: Cores.onPrimaryMuted,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 20,
            bottom: 20,
            child: Tocavel(
              onTap: onPlay,
              semanticLabel: 'Jogar agora',
              child: Container(
                height: Tamanhos.touchMin,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: Cores.surface,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    const Icone(
                      Icones.swords,
                      size: 18,
                      color: Cores.primaryDark,
                    ),
                    Text(
                      'Jogar agora',
                      style: Tipografia.button.copyWith(
                        fontSize: 15,
                        letterSpacing: 0,
                        color: Cores.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
