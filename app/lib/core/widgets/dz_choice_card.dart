import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import 'dz_3d_box.dart';
import 'dz_icon.dart';
import 'dz_tappable.dart';

/// Opção que se escolhe com um toque (A09 meta, Z02 opções): cartão 3D
/// de 68 dp, raio 18, com um círculo à direita. Escolhida: fundo
/// `secondaryContainer`, borda verde e visto no círculo.
class DzChoiceCard extends StatelessWidget {
  const DzChoiceCard({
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
    return DzTappable(
      onTap: onTap,
      selected: selected,
      semanticLabel: semanticLabel,
      child: Dz3DBox(
        height: height,
        radius: 18,
        color: selected ? DzColors.secondaryContainer : DzColors.surface,
        borderColor: selected ? DzColors.primary : DzColors.outlineVariant,
        baseColor: selected
            ? DzColors.primary.withValues(alpha: 0x55 / 0xFF)
            : DzColors.outlineVariant,
        // 16 dp no HTML, menos a borda de 2 dp.
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          spacing: 14,
          children: [
            Expanded(child: child),
            _Radio(selected: selected),
          ],
        ),
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? DzColors.primary : null,
        border: selected
            ? null
            : Border.all(color: DzColors.outlineVariant, width: 2),
      ),
      child: selected
          ? const Center(
              child: DzIcon(
                DzIcons.check,
                size: 14,
                color: DzColors.onPrimary,
                strokeWidth: 3,
              ),
            )
          : null,
    );
  }
}
