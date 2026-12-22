import 'package:flutter/widgets.dart';

import '../../app/aparencia.dart';
import 'icone.dart';
import 'tocavel.dart';

/// Linha de lista dos ecrãs de perfil e definições (E21, E24, E25, E27):
/// [leading], título e subtítulo, e à direita uma seta (se for tocável) ou
/// o [trailing]. Linha de 1 dp `divider` por baixo.
class LinhaLista extends StatelessWidget {
  const LinhaLista({
    super.key,
    required this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.large = false,
  });

  final Widget leading;
  final String title;
  final String? subtitle;

  /// Em vez da seta (ex.: o selo «Ligado», um interruptor).
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Pacotes do E25: 64 dp, título 17 e subtítulo 13 (em vez de 56, 16, 12).
  final bool large;

  @override
  Widget build(BuildContext context) {
    final end =
        trailing ??
        (onTap == null
            ? null
            : const Icone(
                Icones.chevronRight,
                size: 20,
                color: Cores.onSurfaceVariant,
              ));
    final row = Container(
      // Altura mínima mais a linha de 1 dp, como no HTML.
      constraints: BoxConstraints(minHeight: (large ? 64 : 56) + 1),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Cores.divider)),
      ),
      child: Row(
        spacing: 14,
        children: [
          leading,
          Expanded(
            child: TextoLinha(title: title, subtitle: subtitle, large: large),
          ),
          ?end,
        ],
      ),
    );
    if (onTap == null) return MergeSemantics(child: row);
    return Tocavel(
      onTap: onTap,
      semanticLabel: [title, ?subtitle].join(', '),
      child: row,
    );
  }
}

/// Título e subtítulo de uma linha. [large]: 17/500 e 13 (interruptores e
/// pacotes); normal: 16/500 e 12.
class TextoLinha extends StatelessWidget {
  const TextoLinha({
    super.key,
    required this.title,
    this.subtitle,
    this.large = false,
  });

  final String title;
  final String? subtitle;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: Tipografia.bodyLarge.copyWith(
            fontSize: large ? 17 : 16,
            height: 1.25,
            color: Cores.onSurface,
          ),
        ),
        if (subtitle case final subtitle?) ...[
          SizedBox(height: large ? 2 : 1),
          Text(
            subtitle,
            style: Tipografia.bodySmall.copyWith(
              fontSize: large ? 13 : 12,
              height: 1.3,
              color: Cores.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
