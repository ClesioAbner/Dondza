import 'package:flutter/widgets.dart';

import '../../../app/aparencia.dart';
import '../../../core/widgets/componentes.dart';

/// Cartão azul «Sequência protegida» do X01: quantas proteções há.
class CartaoCongelar extends StatelessWidget {
  const CartaoCongelar({super.key, required this.freezes});

  final int freezes;

  @override
  Widget build(BuildContext context) {
    final count = freezes == 1 ? '1 proteção' : '$freezes proteções';
    return Container(
      // 14 × 12 no HTML, menos a borda de 1 dp (lá é uma sombra inset).
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: Cores.freezeContainer,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Cores.freezeOutline),
      ),
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Cores.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icone(Icones.freeze, size: 22, color: Cores.freeze),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 1,
              children: [
                Text(
                  'Sequência protegida',
                  style: Tipografia.body.copyWith(
                    fontSize: 15,
                    height: 1.2,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  'Tens $count. Se falhares um dia, a sequência não se perde.',
                  style: Tipografia.bodySmall.copyWith(
                    fontSize: 12,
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
