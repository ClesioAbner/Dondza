import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import '../domain/sala.dart';

/// A sala a carregar (ou a ser criada), por baixo do topo: o jogo, o
/// cartão do código, «Quantos jogam?», «Na sala» e as pessoas. Os títulos
/// ficam; o resto vai em cinzento. Vai dentro de uma [ZonaEsqueleto], com
/// as margens de quem a usa.
class EsqueletoSala extends StatelessWidget {
  const EsqueletoSala({super.key});

  /// O cartão do código: o rótulo, o código e «Convidar».
  static const _alturaCodigo = 168.0;

  /// As pessoas que se vêem antes de a lista esbater.
  static const _pessoas = 4;

  @override
  Widget build(BuildContext context) {
    final seccao = context.letra.titulo.copyWith(fontSize: 22);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(
          height: Altura.toque,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Esqueleto.linha(largura: 190),
          ),
        ),
        const SizedBox(height: 4),
        const Esqueleto(altura: _alturaCodigo, raio: Raio.foco),
        const SizedBox(height: 22),
        Text('Quantos jogam?', style: seccao),
        const SizedBox(height: 12),
        EsqueletoSegmentos(Sala.opcoesLugares.length, claro: true),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(child: Text('Na sala', style: seccao)),
            const Esqueleto.linha(largura: 48),
          ],
        ),
        const SizedBox(height: 12),
        const EsqueletoLista(
          linhas: _pessoas,
          tamanhoIcone: 40,
          iconeRedondo: true,
          direita: true,
          seta: false,
        ),
      ],
    );
  }
}
