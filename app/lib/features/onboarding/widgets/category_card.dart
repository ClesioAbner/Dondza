import 'package:flutter/widgets.dart';

import '../../../app/theme.dart';
import '../../../core/catalog/category.dart';
import '../../../core/widgets/widgets.dart';

/// Cartão de um tema no J02: ícone de 68 dp, nome e descrição.
///
/// O escolhido tem fundo verde claro, borda verde e um visto (o estado
/// não depende só da cor).
class CategoryCard extends StatelessWidget {
  const CategoryCard({
    super.key,
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final Category category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DzTappable(
      onTap: onTap,
      selected: selected,
      semanticLabel: selected ? '${category.name}, escolhida' : category.name,
      child: Dz3DBox(
        height: 156,
        radius: DzRadius.xl,
        color: selected ? DzColors.secondaryContainer : DzColors.surface,
        borderColor: selected ? DzColors.primary : DzColors.outlineVariant,
        baseColor: selected
            ? DzColors.primary.withValues(alpha: 0x55 / 0xFF)
            : DzColors.outlineVariant,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Image.asset(
                  category.icon,
                  width: 68,
                  height: 68,
                  excludeFromSemantics: true,
                ),
                _Texts(category: category),
              ],
            ),
            // A 12 dp do canto do cartão (o padding direito é 14).
            if (selected) const Positioned(right: -2, top: 0, child: _Check()),
          ],
        ),
      ),
    );
  }
}

/// Nome 16/500 e descrição 12 `onSurfaceVariant`.
class _Texts extends StatelessWidget {
  const _Texts({required this.category});

  final Category category;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(category.name, style: DzText.bodyLarge.copyWith(height: 1.2)),
        Text(
          category.subtitle,
          style: DzText.bodySmall.copyWith(
            fontSize: 12,
            height: 1.2,
            color: DzColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Círculo verde de 24 dp com o visto branco.
class _Check extends StatelessWidget {
  const _Check();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: DzColors.primary,
        shape: BoxShape.circle,
      ),
      child: const DzIcon(
        DzIcons.check,
        size: 14,
        strokeWidth: 3,
        color: DzColors.onPrimary,
      ),
    );
  }
}
