import 'package:flutter/widgets.dart';

import '../../app/tokens.dart';
import 'dz_icon.dart';
import 'dz_tappable.dart';

/// Botão só com ícone, com alvo de 44 dp e texto para o leitor de ecrã
/// (ex.: «Sair da lição», «Voltar», «Fechar»).
class DzIconButton extends StatelessWidget {
  const DzIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.color = DzColors.onSurface,
    this.iconSize = 24,
  });

  final DzIcons icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final Color color;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return DzTappable(
      onTap: onPressed,
      semanticLabel: semanticLabel,
      child: SizedBox.square(
        dimension: DzSizes.touchMin,
        child: Center(
          child: DzIcon(icon, size: iconSize, color: color),
        ),
      ),
    );
  }
}
