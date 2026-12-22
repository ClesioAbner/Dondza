import 'package:flutter/widgets.dart';

import '../../app/aparencia.dart';
import 'interruptor.dart';
import 'linha_lista.dart';
import 'tocavel.dart';

/// Linha de 72 dp com título 17/500, subtítulo 13 e um [Interruptor]
/// (E25, E26, E29). Tocar em qualquer parte da linha muda o valor.
class LinhaInterruptor extends StatelessWidget {
  const LinhaInterruptor({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      label: [title, ?subtitle].join(', '),
      excludeSemantics: true,
      child: Tocavel(
        onTap: () => onChanged(!value),
        child: Container(
          // 72 dp mais a linha de 1 dp, como no HTML.
          constraints: const BoxConstraints(minHeight: 72 + 1),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Cores.divider)),
          ),
          child: Row(
            spacing: 14,
            children: [
              Expanded(
                child: TextoLinha(
                  title: title,
                  subtitle: subtitle,
                  large: true,
                ),
              ),
              Interruptor(
                value: value,
                semanticLabel: title,
                onChanged: onChanged,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
