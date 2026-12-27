import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import '../domain/jogo_grupo.dart';

/// Os pontos dos quatro (Duelo4): cada um num quadrado claro, com o círculo
/// das iniciais e as certas por baixo.
class PlacarGrupo extends StatelessWidget {
  const PlacarGrupo({super.key, required this.partida});

  final PartidaGrupo partida;

  /// As cores dos círculos, pela ordem dos jogadores (tu primeiro).
  static const cores = [
    Cor.verde,
    CorExtra.laranjaTexto,
    CorExtra.azulJogador,
    CorExtra.roxoJogador,
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final (i, jogador) in partida.jogadores.indexed) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              label: '${jogador.nome}: ${partida.pontosDe(jogador)} pontos',
              excludeSemantics: true,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: Cor.superficie,
                  borderRadius: BorderRadius.circular(Raio.campo),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: cores[i % cores.length],
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        jogador.iniciais,
                        style: Letra.pequena.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: CorExtra.branco,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text('${partida.pontosDe(jogador)}', style: Letra.contador),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
