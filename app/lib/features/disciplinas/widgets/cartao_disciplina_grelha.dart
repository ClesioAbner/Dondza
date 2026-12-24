import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import '../domain/disciplina.dart';

/// Cartão de uma disciplina na grelha do Outras: imagem de 68 e o nome.
class CartaoDisciplinaGrelha extends StatelessWidget {
  const CartaoDisciplinaGrelha({
    super.key,
    required this.disciplina,
    required this.onTap,
  });

  final Disciplina disciplina;
  final VoidCallback onTap;

  static const _altura = 122.0;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      rotulo: disciplina.nome,
      // Altura mínima: com a letra grande, o nome cresce sem transbordar.
      child: Container(
        constraints: const BoxConstraints(minHeight: _altura),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          color: CorExtra.branco,
          borderRadius: BorderRadius.circular(Raio.cartaoEscuro),
          boxShadow: Sombra.cartao,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Imagem(disciplina.imagem, largura: 68, altura: 68),
            const SizedBox(height: 6),
            // `min-height: 29px`: os nomes de uma e de duas linhas alinham.
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 29),
              child: Center(
                widthFactor: 1,
                child: Text(
                  disciplina.nome,
                  textAlign: TextAlign.center,
                  style: Letra.pequena.copyWith(height: 1.2, letterSpacing: 0),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
