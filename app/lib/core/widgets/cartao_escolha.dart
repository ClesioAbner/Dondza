import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import 'caixa_3d.dart';
import 'icone.dart';
import 'tocavel.dart';

/// Opção que se escolhe com um toque (A09 meta, Z02 opções): cartão 3D
/// de 68 dp, raio 18, com um círculo à direita. Escolhida: fundo
/// `secondaryContainer`, borda verde e visto no círculo.
class CartaoEscolha extends StatelessWidget {
  const CartaoEscolha({
    super.key,
    required this.selected,
    required this.onTap,
    required this.semanticLabel,
    required this.child,
    this.height = 68,
  });

  final bool selected;
  final VoidCallback onTap;
  final String semanticLabel;
  final Widget child;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      selected: selected,
      semanticLabel: semanticLabel,
      child: Caixa3D(
        height: height,
        radius: 18,
        color: selected ? Cores.secondaryContainer : Cores.surface,
        borderColor: selected ? Cores.primary : Cores.outlineVariant,
        baseColor: selected
            ? Cores.primary.withValues(alpha: 0x55 / 0xFF)
            : Cores.outlineVariant,
        // 16 dp no HTML, menos a borda de 2 dp.
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          spacing: 14,
          children: [
            Expanded(child: child),
            _Circulo(selected: selected),
          ],
        ),
      ),
    );
  }
}

class _Circulo extends StatelessWidget {
  const _Circulo({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? Cores.primary : null,
        border: selected
            ? null
            : Border.all(color: Cores.outlineVariant, width: 2),
      ),
      child: selected
          ? const Center(
              child: Icone(
                Icones.check,
                size: 14,
                color: Cores.onPrimary,
                strokeWidth: 3,
              ),
            )
          : null,
    );
  }
}
