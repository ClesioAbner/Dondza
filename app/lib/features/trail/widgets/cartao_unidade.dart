import 'package:flutter/widgets.dart';

import '../../../app/aparencia.dart';
import '../../../core/movimento.dart';
import '../../../core/nivel_trilha.dart';
import '../../../core/widgets/componentes.dart';
import '../domain/unidade_trilha.dart';

/// Cartão da unidade no topo da trilha: «NÍVEL 2  MÉDIO  UNIDADE 3», o
/// título e a barra de progresso. A cor muda com o nível.
class CartaoUnidade extends StatelessWidget {
  const CartaoUnidade({super.key, required this.unit, required this.progress});

  final UnidadeTrilha unit;

  /// Parte feita da unidade (0–1).
  final double progress;

  @override
  Widget build(BuildContext context) {
    final style = _EstiloUnidade.of(unit.level);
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
      child: Caixa3D(
        radius: Raios.xl,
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
                      fontFamily: Tipografia.family,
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
                    style: Tipografia.question.copyWith(
                      height: 1.2,
                      color: style.foreground,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _LinhaProgresso(value: progress, style: style),
                ],
              ),
            ),
            _IconeUnidade(style: style),
          ],
        ),
      ),
    );
  }
}

/// Barra de 6 dp que se enche ao abrir (`.fill`, 1 s).
class _LinhaProgresso extends StatelessWidget {
  const _LinhaProgresso({required this.value, required this.style});

  final double value;
  final _EstiloUnidade style;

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
class _IconeUnidade extends StatelessWidget {
  const _IconeUnidade({required this.style});

  final _EstiloUnidade style;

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
      child: Icone(style.icon, size: 22, color: style.iconColor),
    );
  }
}

/// Cores do cartão em cada nível (T04 verde claro, T01 verde, T03 laranja).
class _EstiloUnidade {
  const _EstiloUnidade({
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
  final Icones icon;

  static _EstiloUnidade of(NivelTrilha level) => switch (level) {
    NivelTrilha.iniciante => const _EstiloUnidade(
      background: Cores.secondaryContainer,
      base: Cores.outlineVariant,
      foreground: Cores.onSecondaryContainer,
      heading: Cores.primary,
      track: Cores.surface,
      fill: Cores.primary,
      iconBorder: Color(0x55336A4C),
      iconColor: Cores.primary,
      icon: Icones.book,
    ),
    NivelTrilha.medio => const _EstiloUnidade(
      background: Cores.primary,
      base: Cores.primaryDark,
      foreground: Cores.onPrimary,
      heading: Cores.secondaryContainer,
      track: Color(0x33FFFFFF),
      fill: Cores.onPrimary,
      iconBorder: Color(0x59FFFFFF),
      iconColor: Cores.onPrimary,
      icon: Icones.book,
    ),
    NivelTrilha.dificil => const _EstiloUnidade(
      background: Cores.accent,
      base: Cores.accentDark,
      foreground: Cores.onPrimary,
      heading: Cores.accentPale,
      track: Color(0x33FFFFFF),
      fill: Cores.onPrimary,
      iconBorder: Color(0x59FFFFFF),
      iconColor: Cores.onPrimary,
      icon: Icones.award,
    ),
  };
}
