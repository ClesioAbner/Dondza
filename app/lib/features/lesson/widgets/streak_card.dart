import 'package:flutter/widgets.dart';

import '../../../app/theme.dart';
import '../../../core/motion.dart';
import '../../../core/widgets/widgets.dart';

/// Cartão da sequência no B13: a chama acende depois do XP contar.
class StreakCard extends StatelessWidget {
  const StreakCard({super.key, required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final title = days == 1 ? '1 dia de sequência' : '$days dias de sequência';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: DzColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(DzRadius.l),
      ),
      child: Row(
        spacing: 12,
        children: [
          const DzIcon(
            DzIcons.flame,
            size: 26,
            color: DzColors.accent,
          ).dzAnimate(context).dzIgnite(),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  title,
                  style: DzText.body.copyWith(
                    fontWeight: FontWeight.w500,
                    height: 1.2,
                  ),
                ),
                Text(
                  'Volta amanhã para chegar aos ${days + 1}.',
                  style: DzText.bodySmall.copyWith(
                    height: 1.2,
                    color: DzColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
