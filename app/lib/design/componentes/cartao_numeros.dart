import 'package:flutter/widgets.dart';

import '../cores_tema.dart';
import '../medidas.dart';

/// Um cartão branco com dois a quatro números lado a lado, cada um com o
/// rótulo por baixo e um traço entre eles: «7 dias seguidos», «520 XP» e
/// «12.º na liga» no Perfil; as perguntas, as certas e os dias seguidos no
/// Progresso.
class CartaoNumeros extends StatelessWidget {
  const CartaoNumeros(this.numeros, {super.key})
    : assert(numeros.length >= 2 && numeros.length <= 4);

  /// O valor e o rótulo de cada número, da esquerda para a direita.
  final List<(String valor, String rotulo)> numeros;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
      decoration: BoxDecoration(
        color: context.cores.cartao,
        borderRadius: BorderRadius.circular(Raio.cartaoFoto),
        boxShadow: Sombra.suave,
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, (valor, rotulo)) in numeros.indexed) ...[
              if (i > 0)
                Container(
                  width: 1,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  color: context.cores.linha,
                ),
              Expanded(child: _Numero(valor, rotulo)),
            ],
          ],
        ),
      ),
    );
  }
}

class _Numero extends StatelessWidget {
  const _Numero(this.valor, this.rotulo);

  final String valor;
  final String rotulo;

  @override
  Widget build(BuildContext context) {
    // O leitor de ecrã lê «520, XP» de uma vez.
    return MergeSemantics(
      child: Column(
        children: [
          Text(
            valor,
            maxLines: 1,
            style: context.letra.tituloAba.copyWith(
              fontSize: 28,
              letterSpacing: -0.8,
            ),
          ),
          Text(
            rotulo,
            textAlign: TextAlign.center,
            style: context.letra.apoio.copyWith(fontSize: 15),
          ),
        ],
      ),
    );
  }
}
