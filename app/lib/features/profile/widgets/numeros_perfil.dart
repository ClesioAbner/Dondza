import 'package:material_ui/material_ui.dart';

import '../../../app/aparencia.dart';
import '../../../core/widgets/componentes.dart';

/// E21: cartão de 76 dp com a sequência, as vitórias e a percentagem de
/// respostas certas, separados por traços de 1 dp.
class NumerosPerfil extends StatelessWidget {
  const NumerosPerfil({
    super.key,
    required this.streak,
    required this.wins,
    required this.accuracy,
  });

  final int streak;
  final int wins;
  final int accuracy;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 76,
      decoration: BoxDecoration(
        color: Cores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(Raios.xl),
      ),
      child: Row(
        children: [
          _Numero(
            value: '$streak',
            label: streak == 1 ? 'dia seguido' : 'dias seguidos',
            icon: Icones.flame,
          ),
          const _Traco(),
          _Numero(value: '$wins', label: wins == 1 ? 'vitória' : 'vitórias'),
          const _Traco(),
          _Numero(value: '$accuracy%', label: 'certas'),
        ],
      ),
    );
  }
}

class _Numero extends StatelessWidget {
  const _Numero({required this.value, required this.label, this.icon});

  final String value;
  final String label;
  final Icones? icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: MergeSemantics(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 4,
              children: [
                if (icon case final icon?)
                  Icone(icon, size: 18, color: Cores.accent),
                Text(
                  value,
                  style: Tipografia.title.copyWith(
                    fontWeight: FontWeight.w500,
                    height: 1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: Tipografia.bodySmall.copyWith(
                fontSize: 12,
                height: 1.2,
                color: Cores.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Traço vertical com 16 dp de margem em cima e em baixo.
class _Traco extends StatelessWidget {
  const _Traco();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      margin: const EdgeInsets.symmetric(vertical: 16),
      color: Cores.outlineVariant,
    );
  }
}
