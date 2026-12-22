import 'package:flutter/widgets.dart';

import '../../app/aparencia.dart';
import 'caixa_3d.dart';
import 'icone.dart';
import 'tocavel.dart';

/// Linha de ação com ícone, título, descrição e seta (X03).
///
/// Mínimo de 68 dp, raio 18, base 3D. [highlighted] marca a opção
/// recomendada (fundo verde claro, borda verde).
class BlocoAcao extends StatelessWidget {
  const BlocoAcao({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.highlighted = false,
  });

  final Icones icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      semanticLabel: title,
      child: Caixa3D(
        radius: 18,
        color: highlighted ? Cores.secondaryContainer : Cores.surface,
        borderColor: highlighted ? Cores.primary : Cores.outlineVariant,
        baseColor: highlighted
            ? Cores.primary.withValues(alpha: 0.33)
            : Cores.outlineVariant,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 68),
          child: Row(
            spacing: 14,
            children: [
              _CaixaIcone(icon: icon, light: highlighted),
              Expanded(
                child: _Textos(title: title, subtitle: subtitle),
              ),
              const Icone(
                Icones.chevronRight,
                size: 18,
                color: Cores.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Quadrado de 40 dp (raio 12) com o ícone verde de 20 dp.
class _CaixaIcone extends StatelessWidget {
  const _CaixaIcone({required this.icon, required this.light});

  final Icones icon;
  final bool light;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: light ? Cores.surface : Cores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icone(icon, size: 20, color: Cores.primary),
    );
  }
}

class _Textos extends StatelessWidget {
  const _Textos({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 2,
      children: [
        Text(title, style: Tipografia.bodyLarge.copyWith(height: 1.2)),
        Text(
          subtitle,
          style: Tipografia.bodySmall.copyWith(
            height: 1.2,
            color: Cores.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
