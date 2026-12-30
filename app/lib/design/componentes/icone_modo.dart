import 'package:flutter/widgets.dart';

import 'imagem.dart';
import 'lista_dondza.dart';

/// A imagem de um modo de jogo nas listas (Jogar, «O que vão jogar?»):
/// quadrada, ou uma bandeira mais baixa, com os cantos redondos.
class IconeModo extends StatelessWidget {
  const IconeModo(
    this.imagem, {
    super.key,
    this.bandeira = false,
    this.lado = ListaDondza.tamanhoIconeOmissao,
  });

  final String imagem;
  final bool bandeira;
  final double lado;

  @override
  Widget build(BuildContext context) {
    if (!bandeira) return Imagem(imagem, largura: lado, altura: lado);
    return Center(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Imagem(imagem, largura: lado, altura: lado * 2 / 3),
      ),
    );
  }
}
