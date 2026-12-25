import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';

/// SkCaminho: o Caminho a carregar. As abas e os 6 nós em cinzento, com
/// o brilho a passar.
class EsqueletoCaminho extends StatelessWidget {
  const EsqueletoCaminho({super.key});

  /// O `margin-left` de cada nó, de cima para baixo.
  static const _recuos = [190.0, 90.0, 210.0, 60.0, 180.0, 50.0];

  /// O `gap:14px` mais o `margin-top:14px` de cada nó.
  static const _entreNos = 28.0;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'A carregar',
      container: true,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Margem.abas,
          vertical: 8,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Esqueleto(altura: Altura.botao, raio: Raio.botao),
            for (final recuo in _recuos)
              Padding(
                padding: EdgeInsets.only(left: recuo, top: _entreNos),
                child: const Esqueleto(largura: 68, altura: 68, raio: 34),
              ),
          ],
        ),
      ),
    );
  }
}
