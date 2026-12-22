import 'package:flutter/widgets.dart';

import '../../app/aparencia.dart';

/// Etiqueta de 32 dp, raio 8, texto 13 (K02 «7 perguntas», K03 «15 s cada»).
class EtiquetaPlana extends StatelessWidget {
  const EtiquetaPlana(
    this.label, {
    super.key,
    this.background = Cores.surfaceContainerLow,
    this.foreground = Cores.onSurface,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(Raios.s),
      ),
      child: Center(
        widthFactor: 1,
        child: Text(
          label,
          style: Tipografia.bodySmall.copyWith(height: 1.2, color: foreground),
        ),
      ),
    );
  }
}
