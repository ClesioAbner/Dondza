import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../domain/duelo.dart';
import 'avatar_jogador.dart';

/// O cartão do fim da batalha (`9-ganhaste`): uma linha para cada um, com
/// o avatar, o nome, as certas e um traço por pergunta, pela ordem do jogo
/// (verde as tuas certas, laranja as do adversário, cinzento as falhadas).
/// Num desafio que o amigo ainda não jogou (`5-falta-o-amigo`), a linha
/// dele diz só «Ainda não jogou».
class ResumoBatalha extends StatelessWidget {
  /// As marcas de cada um, como na batalha das Bandeiras contra o Dondo.
  const ResumoBatalha({
    super.key,
    required this.adversario,
    required this.marcasTu,
    required this.marcasAdversario,
    required this.total,
    this.aindaNaoJogou = false,
  });

  /// O fim de uma batalha rápida ou de um desafio.
  ResumoBatalha.duelo({super.key, required PartidaDuelo partida})
    : adversario = partida.adversario,
      marcasTu = partida.marcasTu,
      marcasAdversario = partida.marcasAdversario,
      total = partida.total,
      aindaNaoJogou = partida.semAdversario;

  final Jogador adversario;
  final List<bool> marcasTu;
  final List<bool> marcasAdversario;
  final int total;

  /// O amigo do desafio ainda não jogou.
  final bool aindaNaoJogou;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.cores.cartao,
        borderRadius: BorderRadius.circular(Raio.lista),
        border: Border.all(color: context.cores.contornoBloco),
      ),
      child: Column(
        children: [
          _Linha(
            jogador: Jogador.tu,
            nome: 'Tu',
            marcas: marcasTu,
            total: total,
            cor: context.cores.verde,
          ),
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: SizedBox(
              height: 1,
              width: double.infinity,
              child: ColoredBox(color: context.cores.separador),
            ),
          ),
          _Linha(
            jogador: adversario,
            nome: adversario.nome,
            marcas: marcasAdversario,
            total: total,
            cor: Cor.laranja,
            aindaNaoJogou: aindaNaoJogou,
          ),
        ],
      ),
    );
  }
}

class _Linha extends StatelessWidget {
  const _Linha({
    required this.jogador,
    required this.nome,
    required this.marcas,
    required this.total,
    required this.cor,
    this.aindaNaoJogou = false,
  });

  final Jogador jogador;
  final String nome;
  final List<bool> marcas;
  final int total;
  final Color cor;
  final bool aindaNaoJogou;

  static const _aindaNao = 'Ainda não jogou';

  @override
  Widget build(BuildContext context) {
    if (aindaNaoJogou) {
      return Semantics(
        label: '$nome: $_aindaNao',
        excludeSemantics: true,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
          child: Row(
            children: [
              AvatarJogador(jogador, tamanho: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  nome,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.letra.destaque.copyWith(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                _aindaNao,
                style: context.letra.corpo.copyWith(
                  fontSize: 17,
                  color: context.cores.textoSecundario,
                ),
              ),
            ],
          ),
        ),
      );
    }
    final certas = marcas.where((certa) => certa).length;
    // Uma batalha acabada a meio (sem rede) ainda mostra os 10 traços.
    final tracos = total > marcas.length ? total : marcas.length;
    return Semantics(
      label: '$nome: $certas ${certas == 1 ? 'certa' : 'certas'} em $tracos',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
        child: Column(
          children: [
            Row(
              children: [
                AvatarJogador(jogador, tamanho: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    nome,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.letra.destaque.copyWith(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  '$certas',
                  style: context.letra.destaque.copyWith(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              spacing: 4,
              children: [
                for (var i = 0; i < tracos; i++)
                  Expanded(
                    child: Container(
                      height: 7,
                      decoration: BoxDecoration(
                        color: i < marcas.length && marcas[i]
                            ? cor
                            : context.cores.esqueleto,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
