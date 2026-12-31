import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../disciplinas/domain/pergunta_quiz.dart';
import '../domain/sessao_estudo.dart';
import 'figura_documento.dart';

/// O título de uma pergunta do documento: 30 com figura; sem figura, 38
/// até 60 letras e baixa até 26 se for comprida.
class TituloEstudo extends StatelessWidget {
  const TituloEstudo(this.texto, {super.key, this.comFigura = false});

  final String texto;
  final bool comFigura;

  double get _tamanho {
    if (comFigura) return 30;
    final letras = texto.length;
    if (letras <= 60) return 38;
    if (letras <= 80) return 32;
    if (letras <= 110) return 28;
    return 26;
  }

  @override
  Widget build(BuildContext context) {
    final tamanho = _tamanho;
    return Semantics(
      header: true,
      child: Text(
        texto,
        style: TextStyle(
          fontFamily: Letra.familia,
          fontSize: tamanho,
          fontWeight: FontWeight.w800,
          height: 1.12,
          letterSpacing: tamanho >= 32 ? -1.4 : -1,
          color: context.cores.texto,
        ),
      ),
    ).entrar(context);
  }
}

/// «Do teu documento, página 3».
class OrigemEstudo extends StatelessWidget {
  const OrigemEstudo(this.pagina, {super.key});

  final int? pagina;

  @override
  Widget build(BuildContext context) => Text(
    pagina == null ? 'Do teu documento' : 'Do teu documento, página $pagina',
    style: context.letra.corpo.copyWith(
      fontSize: 14.5,
      color: context.cores.textoSecundario,
    ),
  );
}

/// Uma pergunta de escolher (`5-pergunta-com-figura`,
/// `6-pergunta-sem-figura`, `7-certa`, `8-errada`): um só widget. Com
/// figura, o recorte do documento entre o título e as respostas; sem ela,
/// as respostas descem para baixo. Depois de confirmar ficam só a certa e
/// a que escolheu, e a figura encolhe.
class PerguntaEscolha extends StatelessWidget {
  const PerguntaEscolha({
    super.key,
    required this.sessao,
    required this.onEscolher,
  });

  final SessaoEstudo sessao;
  final ValueChanged<int>? onEscolher;

  @override
  Widget build(BuildContext context) {
    final pergunta = sessao.atual;
    final figura = switch (pergunta.figura) {
      final f? when f.mostrar => f,
      _ => null,
    };
    final correcao = sessao.correcao?.correcao;
    final respostas = correcao == null
        ? Respostas(
            opcoes: pergunta.opcoes,
            estados: [
              for (var i = 0; i < pergunta.opcoes.length; i++)
                i == sessao.escolhida
                    ? EstadoOpcao.escolhida
                    : EstadoOpcao.normal,
            ],
            onEscolher: onEscolher,
          )
        : _Corrigidas(opcoes: pergunta.opcoes, correcao: correcao);

    final cima = [
      const SizedBox(height: 14),
      TituloEstudo(pergunta.enunciado, comFigura: figura != null),
      if (figura != null) ...[
        // Depois de confirmar, a página está no pedaço do documento.
        if (correcao == null) ...[
          const SizedBox(height: 6),
          OrigemEstudo(pergunta.pagina),
        ],
        const SizedBox(height: 14),
        FiguraDocumento(
          figura,
          alturaMaxima: switch (correcao) {
            null => 220,
            // Certa: fica uma linha; errada: duas, e a figura encolhe.
            final c when c.certa => 210,
            _ => 145,
          },
        ),
      ],
    ];
    return LayoutBuilder(
      builder: (context, limites) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: limites.maxHeight),
          child: Column(
            key: ValueKey(pergunta.id),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            // Sem figura, as respostas ficam em baixo, perto do polegar.
            mainAxisAlignment: figura == null && correcao == null
                ? MainAxisAlignment.spaceBetween
                : MainAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: cima,
              ),
              Padding(
                padding: EdgeInsets.only(
                  top: figura == null && correcao == null ? 24 : 16,
                  bottom: 16,
                ),
                child: respostas,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Depois de confirmar: a errada (se foi) e a certa, cada uma na sua
/// linha, com a cruz e o visto.
class _Corrigidas extends StatelessWidget {
  const _Corrigidas({required this.opcoes, required this.correcao});

  final List<String> opcoes;
  final Correcao correcao;

  static const _letras = 'ABCDEFGH';

  @override
  Widget build(BuildContext context) {
    final mostrar = {correcao.escolhida, correcao.indiceCerto}.toList()..sort();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (n, i) in mostrar.indexed) ...[
          if (n > 0) const SizedBox(height: 10),
          if (i >= 0 && i < opcoes.length)
            _Linha(
              letra: _letras[i],
              texto: opcoes[i],
              certa: i == correcao.indiceCerto,
            ),
        ],
      ],
    );
  }
}

class _Linha extends StatelessWidget {
  const _Linha({required this.letra, required this.texto, required this.certa});

  final String letra;
  final String texto;
  final bool certa;

  @override
  Widget build(BuildContext context) {
    final estilo = context.letra.botao.copyWith(
      fontSize: 17,
      fontWeight: FontWeight.w700,
      color: CorExtra.branco,
    );
    return Semantics(
      label: '$letra, $texto, ${certa ? 'certa' : 'errada'}',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: certa ? context.cores.verdeCheio : Cor.perigo,
          borderRadius: BorderRadius.circular(Raio.opcao),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 26,
              child: Text(letra, style: estilo.copyWith(fontSize: 15)),
            ),
            Expanded(child: Text(texto, style: estilo)),
            Icone(
              certa ? Icones.certo : Icones.fechar,
              cor: CorExtra.branco,
              tamanho: 22,
              espessura: 3,
            ),
          ],
        ),
      ),
    );
  }
}
