import 'package:flutter/widgets.dart';

import '../../app/theme.dart';
import 'dz_tappable.dart';

/// Escolha segmentada (prancha DsComp1: «Hoje · Turma · 1 contra 1»).
///
/// Fundo `secondaryContainer` com 4 dp de margem; o segmento escolhido é
/// verde cheio, com 40 dp de altura e raio 10.
class SegmentedChoice<T> extends StatelessWidget {
  const SegmentedChoice({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  /// Valor → texto mostrado.
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: DzColors.secondaryContainer,
        borderRadius: BorderRadius.circular(DzRadius.m),
      ),
      child: Row(
        spacing: 4,
        children: [
          for (final MapEntry(:key, :value) in options.entries)
            Expanded(
              child: _Segment(
                label: value,
                selected: key == selected,
                onTap: () => onChanged(key),
              ),
            ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DzTappable(
      onTap: onTap,
      selected: selected,
      semanticLabel: label,
      child: AnimatedContainer(
        duration: DzMotion.tap,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? DzColors.primary : const Color(0x00000000),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: DzText.bodySmall.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: selected ? DzColors.onPrimary : DzColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
