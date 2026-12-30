import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../domain/aula.dart';
import 'desenhos_aquecimento.dart';
import 'lacuna.dart';

/// O desenho do miolo de Experimenta, pelo `visual` do JSON. Um só ecrã
/// para as 12 disciplinas: muda o fundo do cartão e o que vai no meio.
enum Visual {
  cadernoLinhas('caderno_linhas'),
  papelQuadriculado('papel_quadriculado'),
  balao('balao'),
  forcaBloco('forca_bloco'),
  tabelaPeriodica('tabela_periodica'),
  ecraEscuro('ecra_escuro'),
  bandeira('bandeira'),
  linhaDoTempo('linha_do_tempo'),
  imagem('imagem'),
  calendario('calendario'),
  capaLivro('capa_livro'),
  planta('planta'),

  /// Um `visual` que a app ainda não conhece: só o texto, grande.
  simples('');

  const Visual(this.nome);

  final String nome;

  static Visual deNome(String nome) => Visual.values.firstWhere(
    (visual) => visual.nome == nome,
    orElse: () => Visual.simples,
  );

  /// O ecrã de terminal da Informática: cartão escuro, letra clara.
  bool get escuro => this == ecraEscuro;

  /// O fundo do cartão: folha pautada, papel quadriculado, ecrã ou branco.
  Color fundo(CoresDondza tema) => escuro ? Cor.noite : tema.cartao;

  CustomPainter? padrao(CoresDondza tema) => switch (this) {
    papelQuadriculado => PapelQuadriculado(cor: tema.linha),
    cadernoLinhas => FolhaPautada(cor: tema.linha),
    _ => null,
  };
}

/// O meio do cartão: o desenho com a lacuna da resposta.
class MioloAquecimento extends StatelessWidget {
  const MioloAquecimento({
    super.key,
    required this.aula,
    required this.pergunta,
    required this.lacuna,
  });

  final Aula aula;
  final Aquecimento pergunta;
  final Lacuna lacuna;

  /// A bandeira da pergunta da Geografia (`fl_ke.svg`).
  static const bandeiraGeografia = 'ke';

  /// As imagens das perguntas com `visual: imagem`.
  static const imagens = {
    'historia_universal': 'disciplinas/disc_piramides.png',
    'jogos_tradicoes': 'disciplinas/disc_jogos_tradicoes.png',
  };

  @override
  Widget build(BuildContext context) {
    final visual = Visual.deNome(aula.visual);
    final texto = pergunta.texto;
    final desenho = switch (visual) {
      Visual.cadernoLinhas => _FrasePautada(texto, lacuna),
      Visual.papelQuadriculado => Encaixar(
        alinhamento: Alignment.centerLeft,
        child: _TextoGrande(texto, lacuna, tamanho: 84),
      ),
      Visual.balao => Encaixar(child: _Balao(texto, lacuna)),
      Visual.ecraEscuro => _Terminal(texto, lacuna),
      Visual.forcaBloco => _ComTitulo(
        titulo: _tituloComResposta(texto),
        child: const Encaixar(child: ForcaNoBloco()),
      ),
      // A pergunta em cima, sem o sítio da resposta; a resposta aparece
      // junto da planta.
      Visual.planta => _ComTitulo(
        titulo: Text(texto.replaceAll('{r}', '').trim()),
        child: _ComResposta(lacuna, const Planta()),
      ),
      Visual.tabelaPeriodica => Encaixar(child: ElementoQuimico(texto, lacuna)),
      Visual.linhaDoTempo => Encaixar(child: LinhaDoTempo(texto, lacuna)),
      Visual.calendario => _ComRodape(
        rodape: _TextoGrande(texto, lacuna, tamanho: 24),
        child: const Encaixar(child: Calendario()),
      ),
      Visual.capaLivro => Encaixar(child: CapaLivro(texto, lacuna)),
      Visual.bandeira => _ComTitulo(
        titulo: Text(texto),
        child: _ComResposta(
          lacuna,
          const Bandeira(
            bandeiraGeografia,
            largura: 309,
            altura: 206,
            raio: 6,
            anel: [...Bandeira.contornoFino, ...Sombra.cartao],
          ),
        ),
      ),
      Visual.imagem => _ComTitulo(
        titulo: Text(texto),
        child: _ComResposta(
          lacuna,
          Imagem(
            imagens[aula.idFluxo] ?? 'disciplinas/disc_${aula.idFluxo}.png',
            largura: 230,
            altura: 230,
            reduzir: true,
          ),
        ),
      ),
      Visual.simples => Encaixar(
        child: _TextoGrande(texto, lacuna, tamanho: 40),
      ),
    };
    return Semantics(
      label: lacuna.lido(texto),
      child: ExcludeSemantics(child: desenho),
    );
  }

  /// «A força mede-se em», e a resposta a acabar a frase.
  Widget _tituloComResposta(String texto) => Text.rich(
    TextSpan(
      children: [
        TextSpan(text: texto),
        if (lacuna.resposta case final resposta?)
          TextSpan(
            text: ' $resposta',
            style: TextStyle(color: lacuna.cor),
          ),
      ],
    ),
  );
}

/// A pergunta escrita em cima (24/800) e o desenho por baixo.
class _ComTitulo extends StatelessWidget {
  const _ComTitulo({required this.titulo, required this.child});

  final Widget titulo;
  final Widget child;

  static TextStyle estilo(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 24,
    fontWeight: FontWeight.w800,
    height: 1.2,
    letterSpacing: -0.7,
    color: context.cores.texto,
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DefaultTextStyle(style: estilo(context), child: titulo),
        const SizedBox(height: 12),
        Expanded(child: child),
      ],
    );
  }
}

/// O desenho e, por baixo dele, a frase com a lacuna (Cultura geral).
class _ComRodape extends StatelessWidget {
  const _ComRodape({required this.rodape, required this.child});

  final Widget rodape;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: child),
        const SizedBox(height: 12),
        rodape,
        const SizedBox(height: 8),
      ],
    );
  }
}

/// Uma imagem sem lacuna (bandeira, pirâmides): a resposta aparece por
/// baixo, na cor certa.
class _ComResposta extends StatelessWidget {
  const _ComResposta(this.lacuna, this.imagem);

  final Lacuna lacuna;
  final Widget imagem;

  @override
  Widget build(BuildContext context) {
    final resposta = lacuna.resposta;
    return Encaixar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          imagem,
          if (resposta != null) ...[
            const SizedBox(height: 14),
            Text(
              resposta,
              textAlign: TextAlign.center,
              style: _ComTitulo.estilo(context)
                  .copyWith(fontSize: 30, color: lacuna.cor),
            ),
          ],
        ],
      ),
    );
  }
}

/// A frase em letra grande, com a lacuna no meio.
class _TextoGrande extends StatelessWidget {
  const _TextoGrande(this.texto, this.lacuna, {required this.tamanho});

  final String texto;
  final Lacuna lacuna;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(children: lacuna.partes(texto)),
      style: TextStyle(
        fontFamily: Letra.familia,
        fontSize: tamanho,
        fontWeight: FontWeight.w800,
        height: 1.1,
        letterSpacing: -tamanho * 0.035,
        color: lacuna.tinta,
      ),
    );
  }
}

/// O balão de conversa do Inglês, menta, com o canto de baixo em bico.
class _Balao extends StatelessWidget {
  const _Balao(this.texto, this.lacuna);

  final String texto;
  final Lacuna lacuna;

  static const _raio = Radius.circular(32);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 26, 24, 30),
      decoration: BoxDecoration(
        color: context.cores.menta,
        borderRadius: const BorderRadius.only(
          topLeft: _raio,
          topRight: _raio,
          bottomRight: _raio,
        ),
      ),
      child: _TextoGrande(texto, lacuna, tamanho: 46),
    );
  }
}

/// O ecrã de terminal da Informática: um nome de ficheiro e a conta.
class _Terminal extends StatelessWidget {
  const _Terminal(this.texto, this.lacuna);

  final String texto;
  final Lacuna lacuna;

  static const _ficheiro = TextStyle(
    fontFamily: Letra.familia,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.6,
    fontFeatures: [FontFeature.tabularFigures()],
    color: CorExtra.textoNoite,
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('pergunta.txt', style: _ficheiro),
        Expanded(
          child: Encaixar(
            alinhamento: Alignment.centerLeft,
            child: _TextoGrande(texto, lacuna, tamanho: 60),
          ),
        ),
      ],
    );
  }
}

/// A frase do Português na folha pautada, com a lacuna sublinhada a
/// laranja. As linhas da letra assentam nas linhas da folha.
class _FrasePautada extends StatelessWidget {
  const _FrasePautada(this.texto, this.lacuna);

  final String texto;
  final Lacuna lacuna;

  static TextStyle _estilo(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 46,
    fontWeight: FontWeight.w800,
    height: FolhaPautada.entreLinhas / 46,
    letterSpacing: -2,
    color: context.cores.texto,
  );

  /// O espaço da lacuna antes de responder.
  static const _vazio = 92.0;
  static const _sublinhado = 5.0;
  static const _cimo = 10.0;

  @override
  Widget build(BuildContext context) {
    final pedacos = texto.split(Aquecimento.marca);
    final lacuna = WidgetSpan(
      alignment: PlaceholderAlignment.baseline,
      baseline: TextBaseline.alphabetic,
      child: Container(
        constraints: const BoxConstraints(minWidth: _vazio),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: this.lacuna.cor, width: _sublinhado),
          ),
        ),
        child: Text(
          this.lacuna.resposta ?? '\u200B',
          style: _estilo(context).copyWith(color: this.lacuna.cor),
        ),
      ),
    );
    // O cartão não tem margem em cima: a primeira linha de letra assenta
    // 10 acima da primeira linha da folha.
    return Padding(
      padding: const EdgeInsets.only(left: FolhaPautada.margem, top: _cimo),
      child: Encaixar(
        alinhamento: Alignment.topLeft,
        child: Text.rich(
          TextSpan(
            children: [
              for (var i = 0; i < pedacos.length; i++) ...[
                if (i > 0) lacuna,
                TextSpan(text: pedacos[i]),
              ],
            ],
          ),
          style: _estilo(context),
        ),
      ),
    );
  }
}
