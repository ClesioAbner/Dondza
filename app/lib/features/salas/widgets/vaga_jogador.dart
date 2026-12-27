import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import '../../jogar/domain/jogador.dart';

/// Um lugar da sala de espera: o círculo de 60 com as iniciais e o nome por
/// baixo; vazio, o «+» de «Convidar». Os colegas têm o nome sublinhado e
/// abrem a folha do Jogador.
class VagaJogador extends StatelessWidget {
  const VagaJogador({
    super.key,
    required this.jogador,
    required this.cor,
    this.onTap,
  });

  /// Um lugar vazio: «Convidar».
  const VagaJogador.convidar({super.key, required this.onTap})
    : jogador = null,
      cor = CorExtra.vaga;

  final Jogador? jogador;
  final Color cor;
  final VoidCallback? onTap;

  /// As cores dos lugares, por ordem de chegada (Sala).
  static const cores = [
    Cor.verde,
    Cor.verdeEscuro,
    Cor.textoSecundario,
    CorExtra.terceiroLugar,
  ];

  static const _diametro = 60.0;

  @override
  Widget build(BuildContext context) {
    final jogador = this.jogador;
    final nome = jogador?.nome ?? 'Convidar';
    final colega = jogador != null && !jogador.souEu;
    final vaga = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: _diametro,
          height: _diametro,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
          child: Text(
            jogador?.iniciais ?? '+',
            style: Letra.contador.copyWith(
              color: CorExtra.branco,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          nome,
          style: Letra.apoio.copyWith(
            color: Cor.texto,
            fontWeight: FontWeight.w600,
            decoration: colega ? TextDecoration.underline : null,
          ),
        ),
      ],
    );
    final onTap = this.onTap;
    if (onTap == null) {
      return Semantics(label: nome, excludeSemantics: true, child: vaga);
    }
    return Tocavel(
      onTap: onTap,
      rotulo: jogador == null ? 'Convidar um amigo' : nome,
      child: vaga,
    );
  }
}
