import 'package:flutter/widgets.dart';

import '../../../app/aparencia.dart';
import '../../../core/widgets/componentes.dart';

/// Faixa laranja-clara do T03: «2× XP em todas as lições deste nível».
class FaixaBonusXp extends StatelessWidget {
  const FaixaBonusXp({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: Tamanhos.touchMin,
      decoration: BoxDecoration(
        color: Cores.accentContainer,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 8,
        children: [
          const Icone(Icones.sparkle, size: 16, color: Cores.accent),
          Text(
            '2× XP em todas as lições deste nível',
            style: Tipografia.bodySmall.copyWith(
              height: 1.2,
              fontWeight: FontWeight.w500,
              color: Cores.onAccentContainer,
            ),
          ),
        ],
      ),
    );
  }
}
