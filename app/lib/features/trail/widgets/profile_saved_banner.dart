import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/motion.dart';
import '../../../core/widgets/widgets.dart';

/// Aviso verde do T04, logo depois de criar perfil: «Perfil criado. Os
/// teus 40 XP estão guardados.» Entra com mola (`.pop2` do HTML) e fica
/// até se começar a primeira lição.
class ProfileSavedBanner extends StatelessWidget {
  const ProfileSavedBanner({super.key, required this.xp});

  final int xp;

  @override
  Widget build(BuildContext context) {
    final banner = Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: DzColors.secondaryContainer,
          borderRadius: BorderRadius.circular(DzRadius.m),
        ),
        child: Row(
          spacing: 10,
          children: [
            const DzIcon(
              DzIcons.check,
              size: 16,
              color: DzColors.primary,
              strokeWidth: 3,
            ),
            Expanded(
              child: Text(
                'Perfil criado. Os teus $xp XP estão guardados.',
                style: DzText.bodySmall.copyWith(
                  fontWeight: FontWeight.w500,
                  color: DzColors.onSecondaryContainer,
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
        .fadeIn(duration: DzMotion.celebration)
        .scaleXY(
          begin: 0.4,
          end: 1,
          duration: DzMotion.celebration,
          curve: DzMotion.spring,
        );
  }
}
