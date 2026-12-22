import 'package:flutter/widgets.dart';

import '../../../app/theme.dart';
import '../../../core/motion.dart';
import '../../../core/trail_level.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/trail_unit.dart';

/// Cartão da unidade no topo da trilha: «NÍVEL 2  MÉDIO  UNIDADE 3», o
/// título e a barra de progresso. A cor muda com o nível.
class UnitCard extends StatelessWidget {
  const UnitCard({super.key, required this.unit, required this.progress});

  final TrailUnit unit;

  /// Parte feita da unidade (0–1).
  final double progress;

  @override
  Widget build(BuildContext context) {
    final style = _UnitStyle.of(unit.level);
    final level = unit.level;
    // Os espaços largos são os `&ensp;&ensp;` do HTML.
    final heading =
        'NÍVEL ${level.number}\u2002\u2002${level.label.toUpperCase()}'
        '\u2002\u2002UNIDADE ${unit.number}';

    return Semantics(
      container: true,
      label:
          '${level.label}, unidade ${unit.number}: ${unit.title}. '
          '${(progress * 100).round()} % feito',
      excludeSemantics: true,
      child: Dz3DBox(
        radius: DzRadius.xl,
        color: style.background,
        baseColor: style.base,
        depth: 5,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    heading,
                    style: TextStyle(
                      fontFamily: DzText.family,
                      fontSize: 11,
                      height: 1.2,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1.32,
                      color: style.heading,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    unit.title,
                    style: DzText.question.copyWith(
                      height: 1.2,
                      color: style.foreground,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _ProgressLine(value: progress, style: style),
                ],
              ),
            ),
            _UnitIcon(style: style),
          ],
        ),
      ),
    );
  }
}

/// Barra de 6 dp que se enche ao abrir (`.fill`, 1 s).
class _ProgressLine extends StatelessWidget {
  const _ProgressLine({required this.value, required this.style});

  final double value;
  final _UnitStyle style;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: Container(
        height: 6,
        color: style.track,
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: value.clamp(0.0, 1.0),
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: style.fill,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ).dzAnimate(context).dzFill(),
      ),
    );
  }
}

/// Quadrado de 46 dp com borda e o ícone do nível (livro ou medalha).
class _UnitIcon extends StatelessWidget {
  const _UnitIcon({required this.style});

  final _UnitStyle style;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: style.iconBorder, width: 2),
      ),
      child: DzIcon(style.icon, size: 22, color: style.iconColor),
    );
  }
}

/// Cores do cartão em cada nível (T02 verde claro, T01 verde, T03 laranja).
class _UnitStyle {
  const _UnitStyle({
    required this.background,
    required this.base,
    required this.foreground,
    required this.heading,
    required this.track,
    required this.fill,
    required this.iconBorder,
    required this.iconColor,
    required this.icon,
  });

  final Color background;
  final Color base;
  final Color foreground;
  final Color heading;
  final Color track;
  final Color fill;
  final Color iconBorder;
  final Color iconColor;
  final DzIcons icon;

  static _UnitStyle of(TrailLevel level) => switch (level) {
    TrailLevel.iniciante => const _UnitStyle(
      background: DzColors.secondaryContainer,
      base: DzColors.outlineVariant,
      foreground: DzColors.onSecondaryContainer,
      heading: DzColors.primary,
      track: DzColors.surface,
      fill: DzColors.primary,
      iconBorder: Color(0x55336A4C),
      iconColor: DzColors.primary,
      icon: DzIcons.book,
    ),
    TrailLevel.medio => const _UnitStyle(
      background: DzColors.primary,
      base: DzColors.primaryDark,
      foreground: DzColors.onPrimary,
      heading: DzColors.secondaryContainer,
      track: Color(0x33FFFFFF),
      fill: DzColors.onPrimary,
      iconBorder: Color(0x59FFFFFF),
      iconColor: DzColors.onPrimary,
      icon: DzIcons.book,
    ),
    TrailLevel.dificil => const _UnitStyle(
      background: DzColors.accent,
      base: DzColors.accentDark,
      foreground: DzColors.onPrimary,
      heading: DzColors.accentPale,
      track: Color(0x33FFFFFF),
      fill: DzColors.onPrimary,
      iconBorder: Color(0x59FFFFFF),
      iconColor: DzColors.onPrimary,
      icon: DzIcons.award,
    ),
  };
}
