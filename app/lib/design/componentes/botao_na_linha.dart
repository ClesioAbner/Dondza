import 'package:flutter/widgets.dart';

import '../cores_tema.dart';
import '../medidas.dart';
import 'tocavel.dart';

/// O botão pequeno à direita de uma linha («Desbloquear», «Começar»):
/// verde-claro com letra verde, 40 de altura dentro de 48 para o dedo.
class BotaoNaLinha extends StatelessWidget {
  const BotaoNaLinha(this.texto, {super.key, required this.onTap, this.rotulo});

  final String texto;
  final VoidCallback onTap;

  /// O que o leitor de ecrã diz («Desbloquear Hélder»); sem ele, o [texto].
  final String? rotulo;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      rotulo: rotulo ?? texto,
      child: SizedBox(
        height: Altura.toque,
        child: Center(
          widthFactor: 1,
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.cores.botaoSuave,
              borderRadius: BorderRadius.circular(Raio.botaoCartao),
            ),
            child: Text(
              texto,
              style: context.letra.botao.copyWith(
                fontWeight: FontWeight.w800,
                color: context.cores.verdeEscuro,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
