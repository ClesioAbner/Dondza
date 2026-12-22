import 'package:flutter/widgets.dart';

import '../../app/theme.dart';
import '../trail_level.dart';
import 'dz_icon.dart';

/// Pílulas Iniciante · Médio · Difícil no topo da trilha.
///
/// Níveis feitos: verde claro com visto. Atual: verde cheio com ponto
/// (laranja no Difícil). Seguintes: brancos com cadeado.
class LevelStepper extends StatelessWidget {
  const LevelStepper({super.key, required this.current});

  final TrailLevel current;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (final level in TrailLevel.values) {
      if (children.isNotEmpty) children.add(const _Connector());
      children.add(Expanded(child: _Pill(level, current)));
    }
    return Semantics(
      label: 'Nível ${current.number}: ${current.label}',
      excludeSemantics: true,
      child: Row(spacing: 4, children: children),
    );
  }
}

/// Traço de 10 × 2 dp entre as pílulas.
class _Connector extends StatelessWidget {
  const _Connector();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 10,
      height: 2,
      child: ColoredBox(color: DzColors.outlineVariant),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.level, this.current);

  final TrailLevel level;
  final TrailLevel current;

  @override
  Widget build(BuildContext context) {
    final done = level.number < current.number;
    final active = level == current;
    final activeColor = level == TrailLevel.dificil
        ? DzColors.accent
        : DzColors.primary;

    final (background, foreground) = done
        ? (DzColors.secondaryContainer, DzColors.onSecondaryContainer)
        : active
        ? (activeColor, DzColors.onPrimary)
        : (DzColors.surface, DzColors.onSurfaceVariant);

    final Widget marker = done
        ? DzIcon(DzIcons.check, size: 14, color: foreground, strokeWidth: 3)
        : active
        ? const _Dot()
        : DzIcon(DzIcons.lock, size: 13, color: foreground, strokeWidth: 2.2);

    return Container(
      height: 34,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(17),
        border: done || active
            ? null
            : Border.all(color: DzColors.outlineVariant),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 6,
        children: [
          marker,
          // Com letra grande, o nome encolhe com reticências.
          Flexible(
            child: Text(
              level.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: DzText.bodySmall.copyWith(
                fontWeight: FontWeight.w500,
                height: 1.2,
                color: foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ponto branco de 8 dp do nível atual.
class _Dot extends StatelessWidget {
  const _Dot();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.square(
      dimension: 8,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: DzColors.onPrimary,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
