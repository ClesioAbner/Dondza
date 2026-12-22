import 'package:flutter/widgets.dart';

import '../../app/aparencia.dart';
import 'icone.dart';
import 'tocavel.dart';

/// Botões segmentados com contorno, do Material 3 (E23 «Semana · Mês ·
/// Sempre», E29 «Todos · Amigos · Ninguém»): 40 dp, borda `outline`, o
/// escolhido em `secondaryContainer` com um visto (não só pela cor).
class Segmentos<T> extends StatelessWidget {
  const Segmentos({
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
    final entries = options.entries.toList();
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Raios.xl),
        border: Border.all(color: Cores.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          for (final (i, MapEntry(:key, :value)) in entries.indexed)
            Expanded(
              child: _Segmento(
                label: value,
                first: i == 0,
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
    required this.first,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool first;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Cores.onSecondaryContainer : Cores.onSurface;
    return Tocavel(
      onTap: onTap,
      selected: selected,
      semanticLabel: label,
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: selected ? Cores.secondaryContainer : null,
          border: first
              ? null
              : const Border(left: BorderSide(color: Cores.outline)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 6,
          children: [
            if (selected)
              Icone(Icones.check, size: 18, color: color, strokeWidth: 2.2),
            Text(
              label,
              style: Tipografia.bodySmall.copyWith(
                fontSize: 14,
                height: 1.2,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
