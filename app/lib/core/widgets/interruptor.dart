import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../movimento.dart';
import 'icone.dart';
import 'tocavel.dart';

/// Interruptor de 52 × 32 (H38, E25, E26). Ligado: verde com um círculo
/// branco e um visto; desligado: contorno `outline` e círculo pequeno.
/// O estado não depende só da cor: o visto e a posição mudam.
class Interruptor extends StatelessWidget {
  const Interruptor({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final duration = context.reduceMotion ? Duration.zero : Movimento.tap;
    return Semantics(
      toggled: value,
      label: semanticLabel,
      excludeSemantics: true,
      child: Tocavel(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: SizedBox(
          width: 52,
          height: Tamanhos.touchMin,
          child: Center(
            child: AnimatedContainer(
              duration: duration,
              width: 52,
              height: 32,
              decoration: BoxDecoration(
                color: value ? Cores.primary : Cores.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(16),
                border: value
                    ? null
                    : Border.all(color: Cores.outline, width: 2),
              ),
              child: AnimatedAlign(
                duration: duration,
                curve: Movimento.out,
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: value ? 4 : 6),
                  child: value ? const _BolaLigada() : const _BolaDesligada(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BolaLigada extends StatelessWidget {
  const _BolaLigada();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: const BoxDecoration(
        color: Cores.surface,
        shape: BoxShape.circle,
      ),
      child: const Center(
        child: Icone(
          Icones.check,
          size: 16,
          color: Cores.primary,
          strokeWidth: 2.6,
        ),
      ),
    );
  }
}

class _BolaDesligada extends StatelessWidget {
  const _BolaDesligada();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      decoration: const BoxDecoration(
        color: Cores.outline,
        shape: BoxShape.circle,
      ),
    );
  }
}
