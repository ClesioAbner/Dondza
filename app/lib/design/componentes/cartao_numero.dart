import 'package:flutter/widgets.dart';

import '../cores_tema.dart';
import '../medidas.dart';
import 'esqueleto.dart';

/// Um número grande com o rótulo por baixo, num cartão branco.
///
/// - [CartaoNumero.new]: verde a 24, cantos de 18 (as perguntas de cada
///   nível no D_xxx).
/// - [CartaoNumero.resultado]: escuro a 22, cantos de 20 (Resultado).
class CartaoNumero extends StatelessWidget {
  const CartaoNumero({super.key, required this.valor, required this.rotulo})
    : _resultado = false;

  const CartaoNumero.resultado({
    super.key,
    required this.valor,
    required this.rotulo,
  }) : _resultado = true;

  final String valor;
  final String rotulo;
  final bool _resultado;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: '$valor $rotulo',
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: 14,
          horizontal: _resultado ? 8 : 0,
        ),
        decoration: BoxDecoration(
          color: context.cores.cartao,
          borderRadius: BorderRadius.circular(
            _resultado ? Raio.cartao : Raio.opcao,
          ),
          boxShadow: _resultado ? Sombra.suave : Sombra.cartao,
        ),
        child: Column(
          children: [
            Text(
              valor,
              style: context.letra.destaque.copyWith(
                fontSize: _resultado ? 22 : 24,
                color: _resultado ? context.cores.texto : context.cores.verde,
              ),
            ),
            Text(rotulo, style: context.letra.legenda),
          ],
        ),
      ),
    );
  }
}

/// O [CartaoNumero] a carregar: o mesmo cartão, com o número e o rótulo em
/// cinzento.
class EsqueletoCartaoNumero extends StatelessWidget {
  const EsqueletoCartaoNumero({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: context.cores.cartao,
        borderRadius: BorderRadius.circular(Raio.opcao),
        boxShadow: Sombra.cartao,
      ),
      child: const Column(
        children: [
          SizedBox(height: 4),
          Esqueleto.linha(largura: 28, altura: 22),
          SizedBox(height: 8),
          Esqueleto.linha(largura: 56, altura: 10),
          SizedBox(height: 2),
        ],
      ),
    );
  }
}
