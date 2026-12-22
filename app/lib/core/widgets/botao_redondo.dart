import 'package:flutter/widgets.dart';

import '../../app/aparencia.dart';
import 'icone.dart';
import 'tocavel.dart';

/// Botão de ícone redondo de 44 dp, branco com borda `divider`
/// (topo das abas E21 e R01, «Copiar» e «Partilhar» do K07).
class BotaoRedondo extends StatelessWidget {
  const BotaoRedondo({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
  });

  final Icones icon;

  /// O `aria-label` do botão (ex.: «Definições»).
  final String semanticLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onPressed,
      semanticLabel: semanticLabel,
      child: Container(
        width: Tamanhos.touchMin,
        height: Tamanhos.touchMin,
        decoration: BoxDecoration(
          color: Cores.surface,
          shape: BoxShape.circle,
          border: Border.all(color: Cores.divider, width: 1.5),
        ),
        alignment: Alignment.center,
        child: Icone(icon, size: 22, color: Cores.onSurface),
      ),
    );
  }
}
