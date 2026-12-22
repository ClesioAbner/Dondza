import 'package:flutter/widgets.dart';

import '../../app/aparencia.dart';
import 'tocavel.dart';

/// Escolha segmentada (prancha DsComp1: «Hoje · Turma · 1 contra 1»).
///
/// Fundo `secondaryContainer` com 4 dp de margem; o segmento escolhido é
/// verde cheio, com 40 dp de altura e raio 10.
class EscolhaSegmentada<T> extends StatelessWidget {
  const EscolhaSegmentada({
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
        color: Cores.secondaryContainer,
        borderRadius: BorderRadius.circular(Raios.m),
      ),
      child: Row(
        spacing: 4,
        children: [
          for (final MapEntry(:key, :value) in options.entries)
            Expanded(
              child: _Segmento(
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

class _Segmento extends StatelessWidget {
  const _Segmento({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      selected: selected,
      semanticLabel: label,
      child: AnimatedContainer(
        duration: Movimento.tap,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? Cores.primary : const Color(0x00000000),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: Tipografia.bodySmall.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: selected ? Cores.onPrimary : Cores.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
