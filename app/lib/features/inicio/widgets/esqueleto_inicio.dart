import 'package:flutter/widgets.dart';

import '../../../design/design.dart';

/// SkHome: o Início a carregar. O cabeçalho, o cartão verde, as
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
                  Esqueleto(largura: 44, altura: 44, raio: 22),
                  SizedBox(width: 12),
                  Esqueleto(largura: 160, altura: 20, raio: 10),
                ],
              ),
              SizedBox(height: 18),
              Esqueleto(altura: 224, raio: Raio.foco),
              SizedBox(height: 26),
              Esqueleto(largura: 120, altura: 20, raio: 10),
              SizedBox(height: 14),
              // As três linhas de 62, num só bloco.
              Esqueleto(altura: 186, raio: Raio.lista),
              SizedBox(height: 22),
              Esqueleto(altura: 132, raio: Raio.cartaoFoto),
            ],
          ),
        ),
      ),
    );
  }
}
