import 'package:flutter/widgets.dart';

import '../../../design/design.dart';

/// SkHome: o Início a carregar. O cabeçalho, o cartão «Continua», as
/// disciplinas e o cartão da sala em cinzento, com o brilho a passar. Em
/// ecrãs baixos o fim fica cortado, como uma lista que continua para baixo.
class EsqueletoInicio extends StatelessWidget {
  const EsqueletoInicio({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'A carregar',
      container: true,
      excludeSemantics: true,
      child: const SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.fromLTRB(Margem.abas, 9, Margem.abas, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Esqueleto(largura: 48, altura: 48, raio: 24),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Esqueleto(largura: 90, altura: 12, raio: 6),
                        SizedBox(height: 8),
                        Esqueleto(largura: 150, altura: 18, raio: 9),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 27),
              Esqueleto(altura: 196, raio: Raio.cartaoGrande),
              SizedBox(height: 26),
              Esqueleto(largura: 120, altura: 20, raio: 10),
              SizedBox(height: 12),
              Esqueleto(altura: 72, raio: Raio.cartao),
              SizedBox(height: 12),
              Esqueleto(altura: 72, raio: Raio.cartao),
              SizedBox(height: 12),
              Esqueleto(altura: 72, raio: Raio.cartao),
              SizedBox(height: 22),
              Esqueleto(altura: 110, raio: Raio.cartaoFoto),
            ],
          ),
        ),
      ),
    );
  }
}
