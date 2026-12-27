import 'package:flutter/widgets.dart';

import '../../../design/design.dart';

/// Um modo de jogo da aba Jogar («Praticar · Sozinho»): 124 de altura, a
/// imagem de 48 e o «+» em cima, o nome e o detalhe em baixo.
class CartaoModo extends StatelessWidget {
  const CartaoModo({
    super.key,
    required this.imagem,
    required this.titulo,
    required this.detalhe,
    required this.onTap,
  });

  /// Em `assets/img/` (`ic_diario.png`).
  final String imagem;
  final String titulo;
  final String detalhe;
  final VoidCallback onTap;

  static const _altura = 124.0;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      rotulo: '$titulo. $detalhe.',
      child: Container(
        // Altura mínima: com a letra grande do sistema o texto cresce.
        constraints: const BoxConstraints(minHeight: _altura),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: CorExtra.branco,
          borderRadius: BorderRadius.circular(Raio.cartao),
          boxShadow: Sombra.suave,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Imagem(imagem, largura: 48, altura: 48),
                const Spacer(),
                const Icone(Icones.mais, cor: Cor.textoSecundario, tamanho: 20),
              ],
            ),
            const SizedBox(height: 10),
            Text(titulo, style: Letra.seccao),
            const SizedBox(height: 2),
            Text(
              detalhe,
              style: Letra.pequena.copyWith(
                fontWeight: FontWeight.w400,
                color: Cor.textoSecundario,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
