import 'package:flutter/widgets.dart';

import '../../app/aparencia.dart';
import 'icone.dart';

/// Selo de 26 dp com um visto e texto 12/500 em `secondaryContainer`
/// (E21 «Liga Ouro», E27 «Ligado», «Verificado»).
class Selo extends StatelessWidget {
  const Selo(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Cores.secondaryContainer,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          const Icone(
            Icones.check,
            size: 14,
            color: Cores.onSecondaryContainer,
            strokeWidth: 2.6,
          ),
          Text(
            label,
            style: Tipografia.bodySmall.copyWith(
              fontSize: 12,
              height: 1.2,
              fontWeight: FontWeight.w500,
              color: Cores.onSecondaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}
