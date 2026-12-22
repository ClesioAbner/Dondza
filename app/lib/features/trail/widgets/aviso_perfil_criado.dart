import 'package:material_ui/material_ui.dart';

import '../../../app/aparencia.dart';
import '../../../core/movimento.dart';
import '../../../core/widgets/componentes.dart';

/// Aviso verde do T04, logo depois de criar perfil: «Perfil criado. Os
/// teus 40 XP estão guardados.» Entra com mola (`.pop2` do HTML) e fica
/// até se começar a primeira lição.
class AvisoPerfilCriado extends StatelessWidget {
  const AvisoPerfilCriado({super.key, required this.xp});

  final int xp;

  @override
  Widget build(BuildContext context) {
    final banner = Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Cores.secondaryContainer,
          borderRadius: BorderRadius.circular(Raios.m),
        ),
        child: Row(
          spacing: 10,
          children: [
            const Icone(
              Icones.check,
              size: 16,
              color: Cores.primary,
              strokeWidth: 3,
            ),
            Expanded(
              child: Text(
                'Perfil criado. Os teus $xp XP estão guardados.',
                style: Tipografia.bodySmall.copyWith(
                  fontWeight: FontWeight.w500,
                  color: Cores.onSecondaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (context.reduceMotion) return banner;
    return banner
        .animate()
        .fadeIn(duration: Movimento.celebration)
        .scaleXY(
          begin: 0.4,
          end: 1,
          duration: Movimento.celebration,
          curve: Movimento.spring,
        );
  }
}
