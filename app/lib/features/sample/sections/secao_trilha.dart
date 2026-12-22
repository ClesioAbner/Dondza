import 'package:flutter/widgets.dart';

import '../../../core/nivel_trilha.dart';
import '../../../core/widgets/componentes.dart';
import 'secao_amostra.dart';

/// Nós da trilha nos três níveis e o seletor de níveis.
class SecaoTrilha extends StatelessWidget {
  const SecaoTrilha({super.key});

  @override
  Widget build(BuildContext context) {
    return SecaoAmostra(
      title: 'TRILHA',
      children: [
        for (final level in NivelTrilha.values) ...[
          PassosNivel(current: level),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Wrap(
              spacing: 20,
              runSpacing: 20,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final state in EstadoNo.values)
                  NoTrilha(
                    level: level,
                    state: state,
                    onTap: state == EstadoNo.current ? () {} : null,
                    semanticLabel: state == EstadoNo.current
                        ? 'Lição atual, começar'
                        : null,
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
