import 'package:flutter/widgets.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/widgets.dart';

/// Uma vantagem do nível novo (X02): ícone laranja e texto 15/500.
class PerkTile extends StatelessWidget {
  const PerkTile({super.key, required this.icon, required this.text});

  final DzIcons icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Dz3DBox(
      height: 54,
      radius: DzRadius.l,
      color: DzColors.surface,
      borderColor: DzColors.surfaceContainerHigh,
      baseColor: DzColors.surfaceContainerHigh,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: DzColors.accentPale,
              borderRadius: BorderRadius.circular(10),
            ),
            child: DzIcon(
              icon,
              size: 17,
              strokeWidth: 2.2,
              color: DzColors.accentDark,
            ),
          ),
          Text(
            text,
            style: DzText.body.copyWith(
              height: 1.2,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
