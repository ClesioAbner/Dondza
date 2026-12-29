import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import 'linha_documento.dart';

/// Os documentos de Estudar a carregar: o título da lista e três linhas
/// em cinzento (a miniatura, o título e o detalhe), com o brilho a passar.
class EsqueletoDocumentos extends StatelessWidget {
  const EsqueletoDocumentos({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'A carregar',
      container: true,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 36),
          const Esqueleto(largura: 200, altura: 22, raio: 11),
          const SizedBox(height: 16),
          for (var i = 0; i < 3; i++)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  Esqueleto(
                    largura: LinhaDocumento.larguraMiniatura,
                    altura: 53,
                    raio: 4,
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Esqueleto(largura: 170, altura: 16, raio: 8),
                        SizedBox(height: 10),
                        Esqueleto(largura: 110, altura: 12, raio: 6),
                      ],
                    ),
                  ),
                  SizedBox(width: 12),
                  Esqueleto(largura: 40, altura: 40, raio: 20),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
