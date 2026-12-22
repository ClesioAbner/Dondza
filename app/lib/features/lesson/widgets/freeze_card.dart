import 'package:flutter/widgets.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/widgets.dart';

/// Cartão azul «Sequência protegida» do X01: quantas proteções há.
class FreezeCard extends StatelessWidget {
  const FreezeCard({super.key, required this.freezes});

  final int freezes;

  @override
  Widget build(BuildContext context) {
    final count = freezes == 1 ? '1 proteção' : '$freezes proteções';
    return Container(
      // 14 × 12 no HTML, menos a borda de 1 dp (lá é uma sombra inset).
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: DzColors.freezeContainer,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: DzColors.freezeOutline),
      ),
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: DzColors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const DzIcon(
              DzIcons.freeze,
              size: 22,
              color: DzColors.freeze,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 1,
              children: [
                Text(
                  'Sequência protegida',
                  style: DzText.body.copyWith(
                    fontSize: 15,
                    height: 1.2,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  'Tens $count. Se falhares um dia, a sequência não se perde.',
                  style: DzText.bodySmall.copyWith(
                    fontSize: 12,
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
