import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import '../domain/lugar.dart';
import 'foto_com_veu.dart';

/// Um lugar nas listas (`6-mocambique-…`, `7-mundo-…`): a fotografia com o
/// nome e onde fica. O lugar a seguir tem o contorno laranja e «A seguir»;
/// os feitos levam o selo.
class CartaoLugar extends StatelessWidget {
  const CartaoLugar({
    super.key,
    required this.lugar,
    required this.altura,
    required this.onTap,
    this.aSeguir = false,
    this.feito = false,
  });

  final Lugar lugar;
  final double altura;
  final VoidCallback onTap;
  final bool aSeguir;
  final bool feito;

  /// O contorno laranja fica 3 por fora, com 3 de folga.
  static const _contorno = 3.0;
  static const _folga = 3.0;

  /// O que o cartão ocupa a mais do que a fotografia, em cada direcção.
  static const margem = 2 * (_contorno + _folga);

  @override
  Widget build(BuildContext context) {
    final estado = [if (aSeguir) 'a seguir', if (feito) 'feito'].join(', ');
    final foto = FotoComVeu(
      foto: lugar.foto,
      altura: altura,
      raio: Raio.cartaoFoto,
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      child: Stack(
        children: [
          if (aSeguir)
            const Align(alignment: Alignment.topLeft, child: SeloASeguir()),
          if (feito) const Align(alignment: Alignment.topRight, child: _Selo()),
          Align(
            alignment: Alignment.bottomLeft,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lugar.nome,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.letra.tituloAba.copyWith(
                    fontSize: 20,
                    height: 1.1,
                    color: CorExtra.branco,
                  ),
                ),
                Text(
                  lugar.onde,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.letra.corpo.copyWith(
                    color: CorExtra.brancoSuave,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return Tocavel(
      onTap: onTap,
      rotulo: [
        lugar.nome,
        lugar.onde,
        if (estado.isNotEmpty) estado,
      ].join(', '),
      child: aSeguir
          ? Container(
              padding: const EdgeInsets.all(_folga),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(
                  Raio.cartaoFoto + _folga + _contorno,
                ),
                border: Border.all(color: Cor.laranja, width: _contorno),
              ),
              child: foto,
            )
          : Padding(
              padding: const EdgeInsets.all(_folga + _contorno),
              child: foto,
            ),
    );
  }
}

/// A etiqueta laranja «A seguir».
class SeloASeguir extends StatelessWidget {
  const SeloASeguir({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Cor.laranja,
        borderRadius: BorderRadius.circular(Raio.botaoPequeno),
      ),
      child: Text(
        'A seguir',
        style: context.letra.botao.copyWith(
          fontSize: 14,
          color: context.cores.texto,
        ),
      ),
    );
  }
}

/// O selo dos lugares feitos: um círculo branco com o visto verde.
class _Selo extends StatelessWidget {
  const _Selo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: const BoxDecoration(
        color: CorExtra.branco,
        shape: BoxShape.circle,
        boxShadow: Sombra.suave,
      ),
      child: const Center(
        child: Icone(Icones.certo, cor: Cor.verde, tamanho: 18, espessura: 3),
      ),
    );
  }
}
