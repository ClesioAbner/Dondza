import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import '../domain/jogo_grupo.dart';

/// Os três primeiros no pódio (Podio): o 2.º à esquerda, o 1.º no meio e
/// mais alto, o 3.º à direita, com o nome por cima de cada bloco.
class PodioLugares extends StatelessWidget {
  const PodioLugares({super.key, required this.classificacao});

  /// Do primeiro ao último ([PartidaGrupo.classificacao]).
  final List<Classificado> classificacao;

  /// A altura e a cor de cada degrau, do 1.º ao 3.º.
  static const _degraus = [
    (altura: 170.0, cor: Cor.verde),
    (altura: 120.0, cor: Cor.textoSecundario),
    (altura: 90.0, cor: CorExtra.terceiroLugar),
  ];

  /// A ordem no ecrã (2.º, 1.º, 3.º) e o atraso de cada um a entrar.
  static const _ordem = [
    (degrau: 1, atraso: Duration(milliseconds: 300)),
    (degrau: 0, atraso: Duration(milliseconds: 450)),
    (degrau: 2, atraso: Duration(milliseconds: 150)),
  ];

  @override
  Widget build(BuildContext context) {
    final rotulo = [
      for (final c in classificacao)
        '${c.lugar}.º ${c.jogador.nome}, '
            '${c.pontos} ${c.pontos == 1 ? 'certa' : 'certas'}',
    ].join('; ');
    return Semantics(
      label: 'Classificação: $rotulo',
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final (i, lugar) in _ordem.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: lugar.degrau < classificacao.length
                  ? _Degrau(
                      classificado: classificacao[lugar.degrau],
                      altura: _degraus[lugar.degrau].altura,
                      cor: _degraus[lugar.degrau].cor,
                    ).entrar(context, atraso: lugar.atraso)
                  : const SizedBox.shrink(),
            ),
          ],
        ],
      ),
    );
  }
}

class _Degrau extends StatelessWidget {
  const _Degrau({
    required this.classificado,
    required this.altura,
    required this.cor,
  });

  final Classificado classificado;
  final double altura;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          classificado.jogador.nome,
          style: Letra.botao,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),
        Container(
          height: altura,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: cor,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(Raio.botao),
            ),
          ),
          child: Text(
            '${classificado.lugar}',
            style: Letra.pergunta.copyWith(
              fontSize: 32,
              height: Letra.alturaNormal,
              color: CorExtra.branco,
            ),
          ),
        ),
      ],
    );
  }
}
