import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import 'botao_icone.dart';
import 'icone.dart';

/// Topo dos formulários e ecrãs secundários: seta «Voltar», nos passos de
/// criar perfil as 3 barras com «Passo N de 3», e uma ação à direita.
class TopoFormulario extends StatelessWidget {
  const TopoFormulario({
    super.key,
    required this.onBack,
    this.step,
    this.steps = 3,
    this.trailing,
  });

  final VoidCallback onBack;

  /// Passo atual (1…[steps]); `null` esconde o progresso.
  final int? step;
  final int steps;

  /// À direita (ex.: «Guardar» no E28).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    // Seta: 44 dp a 10 dp da esquerda e 10 dp do topo. Barras: 72 dp da
    // esquerda, centradas com a seta.
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 10, 24, 0),
      child: Row(
        spacing: 18,
        children: [
          BotaoIcone(
            icon: Icones.back,
            iconSize: 26,
            semanticLabel: 'Voltar',
            onPressed: onBack,
          ),
          if (step case final step?)
            Expanded(
              child: _BarrasPasso(step: step, steps: steps),
            ),
          if (trailing case final trailing?) ...[const Spacer(), trailing],
        ],
      ),
    );
  }
}

class _BarrasPasso extends StatelessWidget {
  const _BarrasPasso({required this.step, required this.steps});

  final int step;
  final int steps;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: ExcludeSemantics(
            child: Row(
              spacing: 4,
              children: [
                for (var i = 1; i <= steps; i++)
                  Expanded(
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: i <= step
                            ? Cores.primary
                            : Cores.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Text(
          'Passo $step de $steps',
          style: Tipografia.bodySmall.copyWith(color: Cores.onSurfaceVariant),
        ),
      ],
    );
  }
}
