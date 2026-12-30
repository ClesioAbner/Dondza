import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../domain/duelo.dart';
import 'avatar_jogador.dart';

/// Um lado do [TopoBatalha]: quem é, as certas (`null` se ainda não
/// jogou) e a legenda por baixo («Tu», «Tu, 2.º», «Mércia, 1.º»).
typedef LadoBatalha = ({Jogador jogador, int? pontos, String legenda});

/// O topo da batalha (`8-batalha`): tu à esquerda e o outro à direita,
/// cada um com o avatar de 44 e as certas; ao meio, o anel com os segundos
/// que faltam. Também serve o jogo da sala, com o teu lugar e quem vai em
/// 1.º (de 2 a 10 pessoas).
class TopoBatalha extends StatelessWidget {
  const TopoBatalha({
    super.key,
    required this.esquerda,
    required this.direita,
    required this.segundos,
    this.total = RegrasDuelo.segundos,
  });

  /// A batalha 1 contra 1. Num desafio que o amigo ainda não jogou, ele
  /// não tem certas para mostrar: fica só o nome.
  factory TopoBatalha.duelo({
    Key? key,
    required PartidaDuelo partida,
    required int segundos,
  }) => TopoBatalha(
    key: key,
    segundos: segundos,
    esquerda: (jogador: Jogador.tu, pontos: partida.pontosTu, legenda: 'Tu'),
    direita: (
      jogador: partida.adversario,
      pontos: partida.semAdversario ? null : partida.pontosAdversario,
      legenda: partida.adversario.nome,
    ),
  );

  final LadoBatalha esquerda;
  final LadoBatalha direita;

  /// Os segundos que faltam; `null`, sem relógio.
  final int? segundos;

  /// Os segundos de cada pergunta.
  final int total;

  @override
  Widget build(BuildContext context) {
    final segundos = this.segundos;
    // 64 com a letra normal; com letra grande, cresce.
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 64),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: _Jogador(lado: esquerda),
            ),
          ),
          if (segundos != null)
            AnelTempo(
              valor: segundos,
              fraccao: segundos / total,
              rotulo: '$segundos segundos',
            ),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: _Jogador(lado: direita, aDireita: true),
            ),
          ),
        ],
      ),
    );
  }
}

/// O avatar e, ao lado, as certas (24/800) por cima do nome.
class _Jogador extends StatelessWidget {
  const _Jogador({required this.lado, this.aDireita = false});

  final LadoBatalha lado;
  final bool aDireita;

  @override
  Widget build(BuildContext context) {
    final (:jogador, :pontos, legenda: nome) = lado;
    final numeros = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: aDireita
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        if (pontos case final pontos?)
          Text(
            '$pontos',
            style: TextStyle(
              fontFamily: Letra.familia,
              fontSize: 24,
              fontWeight: FontWeight.w800,
              height: 1.05,
              color: context.cores.texto,
            ),
          ),
        Text(
          nome,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.letra.corpo.copyWith(fontSize: 15, height: 1.2),
        ),
      ],
    );
    final avatar = AvatarJogador(jogador, tamanho: 44);
    return Semantics(
      label: pontos == null
          ? nome
          : '$nome, $pontos ${pontos == 1 ? 'certa' : 'certas'}',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: aDireita
            ? [Flexible(child: numeros), const SizedBox(width: 10), avatar]
            : [avatar, const SizedBox(width: 10), Flexible(child: numeros)],
      ),
    );
  }
}
