import 'package:flutter/widgets.dart';

import '../../app/theme.dart';
import 'dz_icon.dart';
import 'dz_tappable.dart';

/// Filtro em pílula de 36 dp (texto 14/500, raio 18).
///
/// Escolhido: verde cheio com visto (o estado não depende só da cor).
/// Não escolhido: branco com borda `outlineVariant`.
class DzFilterChip extends StatelessWidget {
  const DzFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? DzColors.onPrimary : DzColors.onSurface;
    return DzTappable(
      onTap: () => onSelected(!selected),
      selected: selected,
      semanticLabel: label,
      child: AnimatedContainer(
        duration: DzMotion.tap,
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: selected ? DzColors.primary : DzColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: selected ? null : Border.all(color: DzColors.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            if (selected)
              DzIcon(
                DzIcons.check,
                size: 16,
                color: foreground,
                strokeWidth: 3,
              ),
            Text(
              label,
              style: DzText.bodySmall.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
