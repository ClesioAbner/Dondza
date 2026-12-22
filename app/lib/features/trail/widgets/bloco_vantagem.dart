import 'package:flutter/widgets.dart';

import '../../../app/aparencia.dart';
import '../../../core/widgets/componentes.dart';

/// Uma vantagem do nível novo (X02): ícone laranja e texto 15/500.
class BlocoVantagem extends StatelessWidget {
  const BlocoVantagem({super.key, required this.icon, required this.text});

  final Icones icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Caixa3D(
      height: 54,
      radius: Raios.l,
      color: Cores.surface,
      borderColor: Cores.surfaceContainerHigh,
      baseColor: Cores.surfaceContainerHigh,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Cores.accentPale,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icone(
              icon,
              size: 17,
              strokeWidth: 2.2,
              color: Cores.accentDark,
            ),
          ),
          Text(
            text,
            style: Tipografia.body.copyWith(
              height: 1.2,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
