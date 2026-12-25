import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../letra.dart';
import '../medidas.dart';
import 'tocavel.dart';

/// Um botão de escolha (Opcoes: «Escolha múltipla», «10»): 52 de altura,
/// cantos de 16, branco, ou verde com letra branca quando está escolhido.
/// O leitor de ecrã diz se está escolhido.
class BotaoEscolha extends StatelessWidget {
  const BotaoEscolha(
    this.texto, {
    super.key,
    required this.escolhido,
    required this.onTap,
  });

  final String texto;
  final bool escolhido;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      escolhido: escolhido,
      child: Container(
        constraints: const BoxConstraints(minHeight: Altura.campo),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: escolhido ? Cor.verde : CorExtra.branco,
          borderRadius: BorderRadius.circular(Raio.campo),
        ),
        child: Text(
          texto,
          textAlign: TextAlign.center,
          style: Letra.seccao.copyWith(
            color: escolhido ? CorExtra.branco : Cor.texto,
          ),
        ),
      ),
    );
  }
}
