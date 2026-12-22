import 'package:flutter/widgets.dart';

import '../../app/aparencia.dart';
import '../nivel_trilha.dart';
import 'icone.dart';

/// Pílulas Iniciante · Médio · Difícil no topo da trilha.
///
/// Níveis feitos: verde claro com visto. Atual: verde cheio com ponto
/// (laranja no Difícil). Seguintes: brancos com cadeado.
class PassosNivel extends StatelessWidget {
  const PassosNivel({super.key, required this.current});

  final NivelTrilha current;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (final level in NivelTrilha.values) {
      if (children.isNotEmpty) children.add(const _Ligacao());
      children.add(Expanded(child: _Pilula(level, current)));
    }
    return Semantics(
      label: 'Nível ${current.number}: ${current.label}',
      excludeSemantics: true,
      child: Row(spacing: 4, children: children),
    );
  }
}

/// Traço de 10 × 2 dp entre as pílulas.
class _Ligacao extends StatelessWidget {
  const _Ligacao();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 10,
      height: 2,
      child: ColoredBox(color: Cores.outlineVariant),
    );
  }
}

class _Pilula extends StatelessWidget {
  const _Pilula(this.level, this.current);

  final NivelTrilha level;
  final NivelTrilha current;

  @override
  Widget build(BuildContext context) {
    final done = level.number < current.number;
    final active = level == current;
    final activeColor = level == NivelTrilha.dificil
        ? Cores.accent
        : Cores.primary;

    final (background, foreground) = done
        ? (Cores.secondaryContainer, Cores.onSecondaryContainer)
        : active
        ? (activeColor, Cores.onPrimary)
        : (Cores.surface, Cores.onSurfaceVariant);

    final Widget marker = done
        ? Icone(Icones.check, size: 14, color: foreground, strokeWidth: 3)
        : active
        ? const _Ponto()
        : Icone(Icones.lock, size: 13, color: foreground, strokeWidth: 2.2);

    return Container(
      height: 34,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(17),
        border: done || active ? null : Border.all(color: Cores.outlineVariant),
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
              style: Tipografia.bodySmall.copyWith(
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
class _Ponto extends StatelessWidget {
  const _Ponto();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.square(
      dimension: 8,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Cores.onPrimary,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
