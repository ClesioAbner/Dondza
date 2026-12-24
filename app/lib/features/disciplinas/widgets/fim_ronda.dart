import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../domain/ronda.dart';

/// O fim de uma ronda (regras do fluxo: pontuação, lista de erros com a
/// resposta certa e «Jogar outra vez»). Os HTML não o desenham: segue o
/// Resultado, com as mesmas peças.
class FimRonda extends StatelessWidget {
  const FimRonda({
    super.key,
    required this.ronda,
    required this.onVoltar,
    required this.onJogarOutraVez,
  });

  final Ronda ronda;
  final VoidCallback onVoltar;
  final VoidCallback onJogarOutraVez;

  @override
  Widget build(BuildContext context) {
    final erros = ronda.erros;
    final percentagem = ronda.total == 0
        ? 0
        : (ronda.acertos * 100 / ronda.total).round();
    return Scaffold(
      backgroundColor: Cor.fundo,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Margem.ecra, 0, Margem.ecra, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Topo(onVoltar: onVoltar),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Imagem(
                          _mascote(percentagem),
                          largura: 160,
                          altura: 160,
                        ),
                      ).surgir(context),
                      const SizedBox(height: 16),
                      const TituloEcra('Ronda concluída!', centrado: true),
                      const SizedBox(height: 10),
                      SubtituloEcra(
                        'Acertaste ${ronda.acertos} de ${ronda.total}.',
                        centrado: true,
                      ),
                      const SizedBox(height: 24),
                      _Numeros(
                        acertos: ronda.acertos,
                        total: ronda.total,
                        percentagem: percentagem,
                      ),
                      const SizedBox(height: 24),
                      if (erros.isEmpty)
                        Text(
                          'Sem erros. Muito bem!',
                          textAlign: TextAlign.center,
                          style: Letra.seccao.copyWith(color: Cor.verde),
                        )
                      else ...[
                        Semantics(
                          header: true,
                          child: const Text(
                            'Revê as erradas',
                            style: Letra.seccao,
                          ),
                        ),
                        const SizedBox(height: 10),
                        for (final (i, erro) in erros.indexed) ...[
                          if (i > 0) const SizedBox(height: 10),
                          _CartaoErro(erro),
                        ],
                      ],
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              Botao('Jogar outra vez', relevo: true, onTap: onJogarOutraVez),
              const SizedBox(height: 8),
              Botao.texto('Voltar', onTap: onVoltar),
            ],
          ),
        ),
      ),
    );
  }

  /// O Dondo festeja, aprova ou convida a ler mais.
  static String _mascote(int percentagem) => switch (percentagem) {
    >= 80 => 'masc_festa.png',
    >= 50 => 'masc_boa.png',
    _ => 'masc_le.png',
  };
}

class _Numeros extends StatelessWidget {
  const _Numeros({
    required this.acertos,
    required this.total,
    required this.percentagem,
  });

  final int acertos;
  final int total;
  final int percentagem;

  @override
  Widget build(BuildContext context) {
    final cartoes = [
      CartaoNumero.resultado(valor: '$acertos/$total', rotulo: 'certas'),
      CartaoNumero.resultado(valor: '${total - acertos}', rotulo: 'erradas'),
      CartaoNumero.resultado(valor: '$percentagem%', rotulo: 'acerto'),
    ];
    return Row(
      children: [
        for (final (i, cartao) in cartoes.indexed) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: cartao.entrar(
              context,
              atraso: Duration(milliseconds: 200 + 80 * i),
            ),
          ),
        ],
      ],
    );
  }
}

/// Uma pergunta errada: o enunciado, a resposta dada e a certa.
class _CartaoErro extends StatelessWidget {
  const _CartaoErro(this.erro);

  final RespostaDada erro;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label:
          '${erro.pergunta.enunciado} A tua resposta: ${erro.escolhida}. '
          'Certa: ${erro.certa}.',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: CorExtra.branco,
          borderRadius: BorderRadius.circular(Raio.cartao),
          boxShadow: Sombra.suave,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(erro.pergunta.enunciado, style: Letra.seccao),
            const SizedBox(height: 8),
            _Linha(
              icone: Icones.fechar,
              cor: Cor.laranja,
              corTexto: CorExtra.laranjaTexto,
              texto: 'A tua resposta: ${erro.escolhida}',
            ),
            const SizedBox(height: 4),
            _Linha(
              icone: Icones.certo,
              cor: Cor.verde,
              corTexto: Cor.verdeEscuro,
              texto: 'Certa: ${erro.certa}',
            ),
          ],
        ),
      ),
    );
  }
}

class _Linha extends StatelessWidget {
  const _Linha({
    required this.icone,
    required this.cor,
    required this.corTexto,
    required this.texto,
  });

  final String icone;
  final Color cor;
  final Color corTexto;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icone(icone, cor: cor, tamanho: 16, espessura: 2.5),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            texto,
            style: Letra.apoio.copyWith(
              fontWeight: FontWeight.w600,
              color: corTexto,
            ),
          ),
        ),
      ],
    );
  }
}
