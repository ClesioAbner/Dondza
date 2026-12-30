import 'package:flutter/widgets.dart';

import '../cores_tema.dart';
import '../icones.dart';
import '../medidas.dart';
import 'tocavel.dart';

/// O ícone de uma [LinhaComIcone]: o traço, a sua cor e o fundo do quadrado.
typedef IconeLinha = ({String traco, Color cor, Color fundo});

/// Um cartão branco numa linha: o ícone num quadrado de 42, o título, o
/// detalhe e, quando se pode tocar, a seta. Pelo menos 64 de altura.
/// (Batalhas: «Vitória»; Sala: «Bloquear jogador».)
class LinhaComIcone extends StatelessWidget {
  const LinhaComIcone({
    super.key,
    required this.icone,
    required this.titulo,
    this.detalhe,
    this.onTap,
  });

  final IconeLinha icone;
  final String titulo;
  final String? detalhe;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final onTap = this.onTap;
    final linha = Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: context.cores.cartao,
        borderRadius: BorderRadius.circular(Raio.cartao),
        boxShadow: Sombra.suave,
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: icone.fundo,
              borderRadius: BorderRadius.circular(Raio.botaoCartao),
            ),
            child: Icone(icone.traco, cor: icone.cor, tamanho: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: context.letra.seccao),
                if (detalhe case final detalhe?) ...[
                  const SizedBox(height: 2),
                  Text(detalhe, style: context.letra.apoio),
                ],
              ],
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: 12),
            Icone(
              Icones.seguinte,
              cor: context.cores.textoSecundario,
              tamanho: 20,
            ),
          ],
        ],
      ),
    );
    final rotulo = [titulo, ?detalhe].join(', ');
    if (onTap == null) {
      return Semantics(
        container: true,
        label: rotulo,
        excludeSemantics: true,
        child: linha,
      );
    }
    return Tocavel(onTap: onTap, rotulo: rotulo, child: linha);
  }
}
