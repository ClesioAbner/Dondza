import 'package:flutter/widgets.dart';

import '../../app/theme.dart';
import '../motion.dart';
import 'dz_icon.dart';
import 'dz_tappable.dart';

/// Ícone de 22 dp + número 16/500 numa cor (base dos contadores).
class _IconCount extends StatelessWidget {
  const _IconCount({
    required this.icon,
    required this.color,
    required this.value,
    this.iconOverlay,
  });

  final DzIcons icon;
  final Color color;
  final Widget value;
  final Widget? iconOverlay;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: DzSizes.touchMin,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              DzIcon(icon, size: 22, color: color),
              ?iconOverlay,
            ],
          ),
          DefaultTextStyle(
            style: DzText.bodyLarge.copyWith(height: 1.25, color: color),
            child: value,
          ),
        ],
      ),
    );
  }
}

/// Vidas: coração vermelho + número. Toca para abrir o X03.
///
/// Com [animateLoss], mostra a vida a perder-se: o coração sobe e desaparece
/// e o número rola de `count + 1` para `count` (B12).
class HeartsCounter extends StatelessWidget {
  const HeartsCounter({
    super.key,
    required this.count,
    this.onTap,
    this.animateLoss = false,
  });

  final int count;
  final VoidCallback? onTap;
  final bool animateLoss;

  @override
  Widget build(BuildContext context) {
    return DzTappable(
      onTap: onTap,
      semanticLabel: count == 1 ? '1 vida' : '$count vidas',
      child: _IconCount(
        icon: DzIcons.heart,
        color: DzColors.error,
        iconOverlay: animateLoss
            ? const DzIcon(
                DzIcons.heart,
                size: 22,
                color: DzColors.error,
              ).dzAnimate(context).dzHeartLost()
            : null,
        value: animateLoss ? _RollingNumber(count + 1, count) : Text('$count'),
      ),
    );
  }
}

/// Número que rola para cima de [from] para [to] (`.roll`, 300 ms, atraso 400).
class _RollingNumber extends StatelessWidget {
  const _RollingNumber(this.from, this.to);

  final int from;
  final int to;

  static const _lineHeight = 20.0;

  @override
  Widget build(BuildContext context) {
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final n in [from, to])
          SizedBox(height: _lineHeight, child: Text('$n')),
      ],
    );
    // A janela (metade da coluna = 1 linha) fica parada; a coluna sobe.
    return ClipRect(
      child: Align(
        alignment: Alignment.topLeft,
        heightFactor: 0.5,
        child: column
            .dzAnimate(context)
            .custom(
              delay: const Duration(milliseconds: 400),
              duration: const Duration(milliseconds: 300),
              curve: DzCurves.easeInOut,
              builder: (_, t, child) => Transform.translate(
                offset: Offset(0, -_lineHeight * t),
                child: child,
              ),
            ),
      ),
    );
  }
}

/// Sequência: chama laranja + dias. Toca para abrir o X01.
class StreakCounter extends StatelessWidget {
  const StreakCounter({super.key, required this.days, this.onTap});

  final int days;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return DzTappable(
      onTap: onTap,
      semanticLabel: days == 1
          ? 'Sequência de 1 dia'
          : 'Sequência de $days dias',
      child: _IconCount(
        icon: DzIcons.flame,
        color: DzColors.accent,
        value: Text('$days'),
      ),
    );
  }
}

/// XP total: estrela verde + número.
class XpCounter extends StatelessWidget {
  const XpCounter({super.key, required this.xp});

  final int xp;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$xp XP',
      excludeSemantics: true,
      child: _IconCount(
        icon: DzIcons.star,
        color: DzColors.primary,
        value: Text('$xp'),
      ),
    );
  }
}
