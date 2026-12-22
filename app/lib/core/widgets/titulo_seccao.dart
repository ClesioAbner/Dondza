import 'package:flutter/widgets.dart';

import '../../app/aparencia.dart';

/// Título de secção em maiúsculas: 12/500, espaçamento 0.14 em, verde
/// (ex.: «CONTA», «CONQUISTADAS»). [top] é a margem por cima.
class TituloSeccao extends StatelessWidget {
  const TituloSeccao(
    this.text, {
    super.key,
    this.top = 16,
    this.color = Cores.primary,
  });

  final String text;
  final double top;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: Tipografia.label.copyWith(
            fontWeight: FontWeight.w500,
            height: 16 / 12,
            color: color,
          ),
        ),
      ),
    );
  }
}
