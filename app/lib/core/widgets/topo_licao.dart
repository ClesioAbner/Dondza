import 'package:flutter/widgets.dart';

import '../../app/tokens.dart';
import 'barra_progresso.dart';
import 'botao_icone.dart';
import 'contadores.dart';
import 'icone.dart';

/// Topo da lição: «x» de 44 dp, barra de progresso de 14 dp e corações.
/// Os corações levam ao X03.
class TopoLicao extends StatelessWidget {
  const TopoLicao({
    super.key,
    required this.progress,
    required this.lives,
    required this.onClose,
    required this.onHeartsTap,
    this.animateLifeLoss = false,
  });

  /// Progresso da lição, 0–1.
  final double progress;
  final int lives;
  final VoidCallback onClose;
  final VoidCallback onHeartsTap;

  /// Mostra a vida a perder-se (B12).
  final bool animateLifeLoss;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, right: 20),
      child: Row(
        spacing: 12,
        children: [
          BotaoIcone(
            icon: Icones.close,
            semanticLabel: 'Sair da lição',
            color: Cores.onSurfaceVariant,
            onPressed: onClose,
          ),
          Expanded(
            child: BarraProgresso(
              value: progress,
              duration: Movimento.transition,
            ),
          ),
          ContadorVidas(
            count: lives,
            onTap: onHeartsTap,
            animateLoss: animateLifeLoss,
          ),
        ],
      ),
    );
  }
}
