import 'package:material_ui/material_ui.dart';

import '../../../app/aparencia.dart';
import '../../../core/widgets/componentes.dart';

/// O que um jogador respondeu na ronda (K08): verde com borda de 2 dp se
/// acertou, vermelho se errou. O estado também vai no ícone (certo/errado).
class CartaoResposta extends StatelessWidget {
  const CartaoResposta({
    super.key,
    required this.avatar,
    required this.name,
    required this.answer,
    required this.right,
    required this.seconds,
  });

  final Widget avatar;
  final String name;

  /// O texto da opção escolhida (ou «Sem resposta»).
  final String answer;
  final bool right;
  final int seconds;

  @override
  Widget build(BuildContext context) {
    final color = right ? Cores.primary : Cores.error;
    final time = seconds == 1 ? 'em 1 segundo' : 'em $seconds segundos';
    return Semantics(
      label: '$name ${right ? 'acertou' : 'errou'}: $answer, $time',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: right ? Cores.successContainer : Cores.errorContainer,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              spacing: 8,
              children: [
                avatar,
                Flexible(
                  child: Text(
                    name,
                    style: Tipografia.bodyLarge.copyWith(
                      fontSize: 14,
                      height: 1.2,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              spacing: 8,
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icone(
                    right ? Icones.check : Icones.close,
                    size: right ? 18 : 16,
                    color: Cores.onPrimary,
                    strokeWidth: 3,
                  ),
                ),
                Flexible(
                  child: Text(
                    answer,
                    style: Tipografia.question.copyWith(
                      height: 1.2,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              time,
              style: Tipografia.bodySmall.copyWith(
                fontSize: 12,
                height: 1.2,
                color: Cores.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
