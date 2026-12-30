import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../cores_tema.dart';
import '../icones.dart';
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
    this.segundos,
  });

  /// De 0 a 1: as perguntas já respondidas.
  final double progresso;

  /// A pergunta em jogo, a contar de 1.
  final int numero;
  final int total;
  final VoidCallback onSair;

  /// Os segundos que faltam, num jogo com relógio (as salas); `null` sem
  /// relógio.
  final int? segundos;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Altura.topo,
      child: Row(
        children: [
          Tocavel(
            onTap: onSair,
            rotulo: 'Sair',
            child: SizedBox.square(
              dimension: Altura.toque,
              child: Center(
                child: Icone(Icones.fechar, cor: context.cores.texto),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: BarraProgresso(
              valor: progresso,
              rotulo: 'Pergunta $numero de $total',
            ),
          ),
          if (segundos case final segundos?) ...[
            const SizedBox(width: 12),
            Semantics(
              label: '$segundos segundos',
              liveRegion: segundos <= 5,
              excludeSemantics: true,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icone(Icones.relogio, cor: Cor.laranja, tamanho: 18),
                  const SizedBox(width: 4),
                  Text('$segundos s', style: context.letra.contador),
                ],
              ),
            ),
          ],
          const SizedBox(width: 12),
          ExcludeSemantics(
            child: Text('$numero/$total', style: context.letra.contador),
          ),
        ],
      ),
    );
  }
}
