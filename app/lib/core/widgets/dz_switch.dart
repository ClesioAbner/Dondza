import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../motion.dart';
import 'dz_icon.dart';
import 'dz_tappable.dart';

/// Interruptor de 52 × 32 (H38, E25, E26). Ligado: verde com um círculo
/// branco e um visto; desligado: contorno `outline` e círculo pequeno.
/// O estado não depende só da cor: o visto e a posição mudam.
class DzSwitch extends StatelessWidget {
  const DzSwitch({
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
    final duration = context.reduceMotion ? Duration.zero : DzMotion.tap;
    return Semantics(
      toggled: value,
      label: semanticLabel,
      excludeSemantics: true,
      child: DzTappable(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: SizedBox(
          width: 52,
          height: DzSizes.touchMin,
          child: Center(
            child: AnimatedContainer(
              duration: duration,
              width: 52,
              height: 32,
              decoration: BoxDecoration(
                color: value ? DzColors.primary : DzColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(16),
                border: value
                    ? null
                    : Border.all(color: DzColors.outline, width: 2),
              ),
              child: AnimatedAlign(
                duration: duration,
                curve: DzMotion.out,
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: value ? 4 : 6),
                  child: value ? const _OnThumb() : const _OffThumb(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OnThumb extends StatelessWidget {
  const _OnThumb();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: const BoxDecoration(
        color: DzColors.surface,
        shape: BoxShape.circle,
      ),
      child: const Center(
        child: DzIcon(
          DzIcons.check,
          size: 16,
          color: DzColors.primary,
          strokeWidth: 2.6,
        ),
      ),
    );
  }
}

class _OffThumb extends StatelessWidget {
  const _OffThumb();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      decoration: const BoxDecoration(
        color: DzColors.outline,
        shape: BoxShape.circle,
      ),
    );
  }
}
