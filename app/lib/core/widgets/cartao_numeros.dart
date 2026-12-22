import 'package:flutter/widgets.dart';

import '../../app/aparencia.dart';
import 'icone.dart';

/// Um número do [CartaoNumeros]. Com [flame], leva a chama laranja antes.
typedef Numero = ({String value, String label, bool flame});

/// Cartão de 76 dp, `surfaceContainerLow`, raio 20, com números separados
/// por linhas `outlineVariant` (K01 «12 vitórias», K05 «+60 XP»).
class CartaoNumeros extends StatelessWidget {
  const CartaoNumeros({super.key, required this.items, this.large = true});

  final List<Numero> items;

  /// K01: números 24/600 e 6 dp até ao rótulo; K05: 20/500 e 4 dp.
  final bool large;

  @override
  Widget build(BuildContext context) {
    final style = large
        ? Tipografia.title.copyWith(
            fontSize: 24,
            height: 1,
            letterSpacing: -0.24,
          )
        : Tipografia.title.copyWith(
            fontSize: 20,
            height: 1.2,
            fontWeight: FontWeight.w500,
          );
    return Container(
      height: 76,
      decoration: BoxDecoration(
        color: Cores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(Raios.xl),
      ),
      child: Row(
        children: [
          for (final (i, item) in items.indexed) ...[
            if (i > 0)
              Container(
                width: 1,
                margin: const EdgeInsets.symmetric(vertical: 14),
                color: Cores.outlineVariant,
              ),
            Expanded(
              child: Semantics(
                label: '${item.value} ${item.label}',
                excludeSemantics: true,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: large ? 6 : 4,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 4,
                      children: [
                        if (item.flame)
                          Icone(
                            Icones.flame,
                            size: large ? 18 : 16,
                            color: Cores.accent,
                          ),
                        Text(item.value, style: style),
                      ],
                    ),
                    Text(
                      item.label,
                      style: Tipografia.bodySmall.copyWith(
                        fontSize: 12,
                        height: 1.2,
                        color: Cores.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
