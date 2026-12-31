import 'package:flutter/widgets.dart';

import '../cores_tema.dart';
import '../icones.dart';
import '../medidas.dart';
import 'esqueleto.dart';
import 'lista_dondza.dart';
import 'tocavel.dart';

/// Como estão as respostas de uma pergunta.
enum FormaRespostas {
  /// Um bloco com as quatro linhas A a D (a Marra, o estudo, a sala).
  lista,

  /// Quatro cartões, um por baixo do outro (as perguntas de uma
  /// disciplina).
  cartoes,

  /// Quatro imagens em grelha de 2 (as bandeiras, as fotografias).
  grelha,
}

/// Uma pergunta a carregar, no ecrã todo: o × (que já sai), a barra, o
/// número, o contexto, a pergunta em duas linhas, as respostas e (se o
/// houver) o botão, em cinzento.
class EsqueletoPergunta extends StatelessWidget {
  const EsqueletoPergunta({
    super.key,
    required this.onSair,
    this.respostas = FormaRespostas.lista,
    this.comBotao = true,
  });

  final VoidCallback onSair;
  final FormaRespostas respostas;

  /// O botão de baixo («Confirmar»). Sem ele quando tocar na resposta já
  /// responde (as bandeiras).
  final bool comBotao;

  /// O × tem `margin-left: -12px`, como no [TopoJogo].
  static const _recuoSair = 12.0;
  static const _entreRespostas = 12.0;

  @override
  Widget build(BuildContext context) {
    return ZonaEsqueleto(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(
                left: Margem.ecra - _recuoSair,
                right: Margem.ecra,
              ),
              child: SizedBox(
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
                    const Expanded(child: Esqueleto.linha(altura: 8)),
                    const SizedBox(width: 12),
                    const Esqueleto.linha(largura: 36, altura: 12),
                  ],
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  Margem.ecra,
                  24,
                  Margem.ecra,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Esqueleto.linha(largura: 120, altura: 12),
                    const SizedBox(height: 14),
                    const Esqueleto.linha(largura: 270, altura: 26),
                    const SizedBox(height: 10),
                    const Esqueleto.linha(largura: 170, altura: 26),
                    const SizedBox(height: 26),
                    _respostas(),
                  ],
                ),
              ),
            ),
            if (comBotao)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: Margem.ecra),
                child: Esqueleto.botao(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _respostas() => switch (respostas) {
    FormaRespostas.lista => const EsqueletoLista(
      linhas: 4,
      alturaLinha: 56,
      icone: false,
      seta: false,
    ),
    FormaRespostas.cartoes => Column(
      children: [
        for (var i = 0; i < 4; i++) ...[
          if (i > 0) const SizedBox(height: _entreRespostas),
          _Cartao(larguraTexto: Esqueleto.larguraDe(i) * 0.6),
        ],
      ],
    ),
    FormaRespostas.grelha => const Column(
      children: [
        _LinhaGrelha(),
        SizedBox(height: _entreRespostas),
        _LinhaGrelha(),
      ],
    ),
  };
}

/// Uma resposta em cartão: o contorno da [OpcaoResposta] e o texto em
/// cinzento.
class _Cartao extends StatelessWidget {
  const _Cartao({required this.larguraTexto});

  final double larguraTexto;

  @override
  Widget build(BuildContext context) {
    final borda = BorderSide(color: context.cores.contornoBloco, width: 2);
    return Container(
      constraints: const BoxConstraints(minHeight: Altura.opcao),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: context.cores.cartao,
        borderRadius: BorderRadius.circular(Raio.opcao),
        border: Border(
          top: borda,
          left: borda,
          right: borda,
          bottom: borda.copyWith(width: 4),
        ),
      ),
      child: Esqueleto.linha(largura: larguraTexto, altura: 16),
    );
  }
}

/// Duas imagens quadradas, lado a lado.
class _LinhaGrelha extends StatelessWidget {
  const _LinhaGrelha();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: AspectRatio(
            aspectRatio: 1,
            child: Esqueleto(altura: double.infinity, raio: Raio.cartao),
          ),
        ),
        SizedBox(width: EsqueletoPergunta._entreRespostas),
        Expanded(
          child: AspectRatio(
            aspectRatio: 1,
            child: Esqueleto(altura: double.infinity, raio: Raio.cartao),
          ),
        ),
      ],
    );
  }
}
