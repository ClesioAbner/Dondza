import 'package:flutter/widgets.dart';

import '../../app/aparencia.dart';
import 'icone.dart';
import 'tocavel.dart';

/// Filtro em pílula de 36 dp (texto 14/500, raio 18).
///
/// Escolhido: verde cheio com visto (o estado não depende só da cor).
/// Não escolhido: branco com borda `outlineVariant`.
class Filtro extends StatelessWidget {
  const Filtro({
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
    final foreground = selected ? Cores.onPrimary : Cores.onSurface;
    return Tocavel(
      onTap: () => onSelected(!selected),
      selected: selected,
      semanticLabel: label,
      child: AnimatedContainer(
        duration: Movimento.tap,
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: selected ? Cores.primary : Cores.surface,
          borderRadius: BorderRadius.circular(18),
          border: selected ? null : Border.all(color: Cores.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            if (selected)
              Icone(Icones.check, size: 16, color: foreground, strokeWidth: 3),
            Text(
              label,
              style: Tipografia.bodySmall.copyWith(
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
