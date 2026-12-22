import 'package:flutter/widgets.dart';

import '../../app/tokens.dart';
import 'icone.dart';
import 'tocavel.dart';

/// Botão só com ícone, com alvo de 44 dp e texto para o leitor de ecrã
/// (ex.: «Sair da lição», «Voltar», «Fechar»).
class BotaoIcone extends StatelessWidget {
  const BotaoIcone({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.color = Cores.onSurface,
    this.iconSize = 24,
  });

  final Icones icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final Color color;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onPressed,
      semanticLabel: semanticLabel,
      child: SizedBox.square(
        dimension: Tamanhos.touchMin,
        child: Center(
          child: Icone(icon, size: iconSize, color: color),
        ),
      ),
    );
  }
}
