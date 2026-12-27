import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import '../domain/duelo.dart';

/// O topo do Duelo (52 de altura): o × para sair, o teu placar, o relógio
/// laranja e o placar do adversário.
class PlacarDuelo extends StatelessWidget {
  const PlacarDuelo({
    super.key,
    required this.partida,
    required this.segundos,
    required this.onSair,
  });

  final PartidaDuelo partida;

  /// Os segundos que faltam («12 s»).
  final int segundos;
  final VoidCallback onSair;

  @override
  Widget build(BuildContext context) {
    final adversario = partida.adversario;
    return SizedBox(
      height: Altura.topo,
      child: Row(
        children: [
          Transform.translate(
            offset: const Offset(-Topo.recuo, 0),
            child: BotaoIcone(
              icone: Icones.fechar,
              rotulo: 'Sair',
              onTap: onSair,
            ),
          ),
          // O × sai 10 dp para a esquerda: o espaço de 12 conta daí.
          const SizedBox(width: 12 - Topo.recuo),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _Jogador(
                  iniciais: 'Tu',
                  pontos: partida.pontosTu,
                  cor: Cor.verde,
                  rotulo: 'Tu, ${partida.pontosTu}',
                ),
                Semantics(
                  label: '$segundos segundos',
                  excludeSemantics: true,
                  child: Row(
                    children: [
                      const Icone(
                        Icones.relogio,
                        cor: Cor.laranja,
                        tamanho: 18,
                      ),
                      const SizedBox(width: 4),
                      Text('$segundos s', style: Letra.botao),
                    ],
                  ),
                ),
                _Jogador(
                  iniciais: adversario.iniciais,
                  pontos: partida.pontosAdversario,
                  cor: Cor.textoSecundario,
                  rotulo: '${adversario.nome}, ${partida.pontosAdversario}',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// O círculo de 32 com as iniciais e os pontos ao lado.
class _Jogador extends StatelessWidget {
  const _Jogador({
    required this.iniciais,
    required this.pontos,
    required this.cor,
    required this.rotulo,
  });

  final String iniciais;
  final int pontos;
  final Color cor;
  final String rotulo;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: rotulo,
      excludeSemantics: true,
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
            child: Text(
              iniciais,
              style: Letra.pequena.copyWith(
                fontWeight: FontWeight.w800,
                color: CorExtra.branco,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text('$pontos', style: Letra.botao),
        ],
      ),
    );
  }
}
