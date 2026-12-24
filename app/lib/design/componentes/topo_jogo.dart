import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../icones.dart';
import '../letra.dart';
import '../medidas.dart';
import 'barra_progresso.dart';
import 'tocavel.dart';

/// Topo dos jogos (Pergunta, Q_xxx, Geo…): sair (×), a barra da ronda e o
/// contador «3/10».
class TopoJogo extends StatelessWidget {
  const TopoJogo({
    super.key,
    required this.progresso,
    required this.numero,
    required this.total,
    required this.onSair,
  });

  /// De 0 a 1: as perguntas já respondidas.
  final double progresso;

  /// A pergunta em jogo, a contar de 1.
  final int numero;
  final int total;
  final VoidCallback onSair;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Altura.topo,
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
              valor: progresso,
              rotulo: 'Pergunta $numero de $total',
            ),
          ),
          const SizedBox(width: 12),
          ExcludeSemantics(
            child: Text('$numero/$total', style: Letra.contador),
          ),
        ],
      ),
    );
  }
}
