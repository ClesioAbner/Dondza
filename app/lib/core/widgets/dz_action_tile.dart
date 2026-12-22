import 'package:flutter/widgets.dart';

import '../../app/theme.dart';
import 'dz_3d_box.dart';
import 'dz_icon.dart';
import 'dz_tappable.dart';

/// Linha de ação com ícone, título, descrição e seta (X03).
///
/// Mínimo de 68 dp, raio 18, base 3D. [highlighted] marca a opção
/// recomendada (fundo verde claro, borda verde).
class DzActionTile extends StatelessWidget {
  const DzActionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.highlighted = false,
  });

  final DzIcons icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return DzTappable(
      onTap: onTap,
      semanticLabel: title,
      child: Dz3DBox(
        radius: 18,
        color: highlighted ? DzColors.secondaryContainer : DzColors.surface,
        borderColor: highlighted ? DzColors.primary : DzColors.outlineVariant,
        baseColor: highlighted
            ? DzColors.primary.withValues(alpha: 0.33)
            : DzColors.outlineVariant,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 68),
          child: Row(
            spacing: 14,
            children: [
              _IconBox(icon: icon, light: highlighted),
              Expanded(
                child: _Texts(title: title, subtitle: subtitle),
              ),
              const DzIcon(
                DzIcons.chevronRight,
                size: 18,
                color: DzColors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Quadrado de 40 dp (raio 12) com o ícone verde de 20 dp.
class _IconBox extends StatelessWidget {
  const _IconBox({required this.icon, required this.light});

  final DzIcons icon;
  final bool light;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: light ? DzColors.surface : DzColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: DzIcon(icon, size: 20, color: DzColors.primary),
    );
  }
}

class _Texts extends StatelessWidget {
  const _Texts({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 2,
      children: [
        Text(title, style: DzText.bodyLarge.copyWith(height: 1.2)),
        Text(
          subtitle,
          style: DzText.bodySmall.copyWith(
            height: 1.2,
            color: DzColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
