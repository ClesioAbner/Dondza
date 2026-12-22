import 'package:flutter/widgets.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/widgets.dart';

/// Faixa laranja-clara do T03: «2× XP em todas as lições deste nível».
class XpBonusBanner extends StatelessWidget {
  const XpBonusBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: DzSizes.touchMin,
      decoration: BoxDecoration(
        color: DzColors.accentContainer,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 8,
        children: [
          const DzIcon(DzIcons.sparkle, size: 16, color: DzColors.accent),
          Text(
            '2× XP em todas as lições deste nível',
            style: DzText.bodySmall.copyWith(
              height: 1.2,
              fontWeight: FontWeight.w500,
              color: DzColors.onAccentContainer,
            ),
          ),
        ],
      ),
    );
  }
}
