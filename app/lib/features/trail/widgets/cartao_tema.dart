import 'package:flutter/widgets.dart';

import '../../../app/aparencia.dart';
import '../../../core/catalog/tema.dart';
import '../../../core/widgets/componentes.dart';

/// Cartão de um tema no J02: ícone de 68 dp, nome e descrição.
///
/// O escolhido tem fundo verde claro, borda verde e um visto (o estado
/// não depende só da cor).
class CartaoTema extends StatelessWidget {
  const CartaoTema({
    super.key,
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final Tema category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      selected: selected,
      semanticLabel: selected ? '${category.name}, escolhida' : category.name,
      child: Caixa3D(
        height: 156,
        radius: Raios.xl,
        color: selected ? Cores.secondaryContainer : Cores.surface,
        borderColor: selected ? Cores.primary : Cores.outlineVariant,
        baseColor: selected
            ? Cores.primary.withValues(alpha: 0x55 / 0xFF)
            : Cores.outlineVariant,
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
                _Textos(category: category),
              ],
            ),
            // A 12 dp do canto do cartão (o padding direito é 14).
            if (selected) const Positioned(right: -2, top: 0, child: _Visto()),
          ],
        ),
      ),
    );
  }
}

/// Nome 16/500 e descrição 12 `onSurfaceVariant`.
class _Textos extends StatelessWidget {
  const _Textos({required this.category});

  final Tema category;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(category.name, style: Tipografia.bodyLarge.copyWith(height: 1.2)),
        Text(
          category.subtitle,
          style: Tipografia.bodySmall.copyWith(
            fontSize: 12,
            height: 1.2,
            color: Cores.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Círculo verde de 24 dp com o visto branco.
class _Visto extends StatelessWidget {
  const _Visto();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Cores.primary,
        shape: BoxShape.circle,
      ),
      child: const Icone(
        Icones.check,
        size: 14,
        strokeWidth: 3,
        color: Cores.onPrimary,
      ),
    );
  }
}
