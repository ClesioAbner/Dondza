import 'package:flutter/widgets.dart';

import '../../../app/aparencia.dart';
import '../../../core/movimento.dart';
import '../../../core/widgets/componentes.dart';

/// Cartão da sequência no B13: a chama acende depois do XP contar.
class CartaoSequencia extends StatelessWidget {
  const CartaoSequencia({super.key, required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final title = days == 1 ? '1 dia de sequência' : '$days dias de sequência';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Cores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(Raios.l),
      ),
      child: Row(
        spacing: 12,
        children: [
          const Icone(
            Icones.flame,
            size: 26,
            color: Cores.accent,
          ).dzAnimate(context).dzIgnite(),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  title,
                  style: Tipografia.body.copyWith(
                    fontWeight: FontWeight.w500,
                    height: 1.2,
                  ),
                ),
                Text(
                  'Volta amanhã para chegar aos ${days + 1}.',
                  style: Tipografia.bodySmall.copyWith(
                    height: 1.2,
                    color: Cores.onSurfaceVariant,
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
