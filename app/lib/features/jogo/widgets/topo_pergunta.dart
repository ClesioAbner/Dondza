import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import '../domain/pergunta_jogo.dart';

/// Topo da Pergunta: sair (×), a barra da ronda e o contador «3/5».
class TopoPergunta extends StatelessWidget {
  const TopoPergunta({super.key, required this.emJogo, required this.onSair});

  final PerguntaEmJogo emJogo;
  final VoidCallback onSair;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: Row(
        children: [
          Tocavel(
            onTap: onSair,
            rotulo: 'Sair',
            child: const SizedBox.square(
              dimension: Altura.toque,
              child: Center(child: Icone(Icones.fechar, cor: Cor.texto)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: BarraProgresso(
              valor: emJogo.progresso,
              rotulo: 'Pergunta ${emJogo.numero} de ${emJogo.total}',
            ),
          ),
          const SizedBox(width: 12),
          ExcludeSemantics(child: Text(emJogo.contador, style: Letra.contador)),
        ],
      ),
    );
  }
}
