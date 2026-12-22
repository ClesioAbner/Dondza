import 'package:flutter/widgets.dart';

import '../../app/tokens.dart';
import 'counters.dart';
import 'dz_icon.dart';
import 'dz_icon_button.dart';
import 'dz_progress_bar.dart';

/// Topo da lição: «x» de 44 dp, barra de progresso de 14 dp e corações.
/// Os corações levam ao X03.
class LessonHeader extends StatelessWidget {
  const LessonHeader({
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
          DzIconButton(
            icon: DzIcons.close,
            semanticLabel: 'Sair da lição',
            color: DzColors.onSurfaceVariant,
            onPressed: onClose,
          ),
          Expanded(
            child: DzProgressBar(
              value: progress,
              duration: DzMotion.transition,
            ),
          ),
          HeartsCounter(
            count: lives,
            onTap: onHeartsTap,
            animateLoss: animateLifeLoss,
          ),
        ],
      ),
    );
  }
}
