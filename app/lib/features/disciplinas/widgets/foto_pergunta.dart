import 'package:flutter/widgets.dart';

import '../../../design/design.dart';

/// A fotografia de uma pergunta sobre um lugar (Volta ao mundo, e os
/// lugares de Moçambique nas batalhas): cantos de 24, sombra, e o autor e
/// a licença num selo escuro no canto. A fotografia só se corta, nunca se
/// altera.
class FotoPergunta extends StatelessWidget {
  const FotoPergunta({
    super.key,
    required this.foto,
    required this.credito,
    this.altura = alturaNormal,
  });

  final String foto;

  /// «Rosino, CC BY-SA 2.0». As licenças CC BY obrigam a mostrá-lo.
  final String? credito;
  final double altura;

  static const alturaNormal = 260.0;

  /// Com a dica aberta, a foto encolhe para a dica caber.
  static const alturaComDica = 190.0;

  @override
  Widget build(BuildContext context) {
    final credito = this.credito;
    return Semantics(
      image: true,
      label: 'Fotografia do lugar',
      child: AnimatedContainer(
        duration: context.semMovimento ? Duration.zero : Movimento.transicao,
        curve: Movimento.curva,
        height: altura,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Raio.cartaoFoto),
          boxShadow: Sombra.cartao,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Imagem(foto, ajuste: BoxFit.cover, reduzir: true),
            if (credito != null)
              Positioned(
                right: 8,
                bottom: 8,
                left: 8,
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: CorExtra.veuFolha,
                      borderRadius: BorderRadius.circular(Raio.botaoPequeno),
                    ),
                    child: Text(
                      credito,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.letra.apoio.copyWith(
                        color: CorExtra.branco,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
