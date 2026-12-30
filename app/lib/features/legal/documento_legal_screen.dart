import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/partilha.dart';
import '../../design/design.dart';
import 'documento_legal.dart';
import 'texto_legal.dart';
import 'widgets/capa_legal.dart';
import 'widgets/partes_legais.dart';

/// Um texto legal, o mesmo ecrã para os quatro e para os Créditos.
///
/// Em cima (`2-politica-capa`): a capa e, numa folha arredondada que sobe
/// por cima dela, «O que mais importa» e o índice; tocar num ponto desce
/// até lá em 300 ms. Mais abaixo (`3-politica-a-ler`): quando a capa sai
/// do ecrã, o título passa para o topo, com a linha laranja de 3 que
/// mostra quanto já se leu. Abre-se com ou sem sessão (a criação da conta
/// mostra-o por cima, sem perder o que já se escreveu).
class EcraDocumentoLegal extends ConsumerStatefulWidget {
  const EcraDocumentoLegal(this.texto, {super.key});

  final TextoLegal texto;

  @override
  ConsumerState<EcraDocumentoLegal> createState() => _EstadoDocumento();
}

class _EstadoDocumento extends ConsumerState<EcraDocumentoLegal> {
  final _deslizar = ScrollController();
  final _capa = GlobalKey();
  final _pontos = <GlobalKey>[];

  /// A capa já saiu do ecrã: o título está no topo.
  var _tituloNoTopo = false;

  /// O topo de leitura: a linha da seta e a linha laranja.
  static const _alturaBarra = 56.0;
  static const _alturaLinha = 3.0;

  /// Tocar num ponto do índice desce até lá neste tempo.
  static const _irParaPonto = Duration(milliseconds: 300);

  /// O espaço entre o topo de leitura e o ponto, depois de descer.
  static const _folgaPonto = 12.0;

  double get _alturaTopo =>
      MediaQuery.paddingOf(context).top + _alturaBarra + _alturaLinha;

  @override
  void initState() {
    super.initState();
    _deslizar.addListener(_aoDeslizar);
  }

  @override
  void dispose() {
    _deslizar.dispose();
    super.dispose();
  }

  void _aoDeslizar() {
    final capa = _capa.currentContext?.size?.height;
    if (capa == null) return;
    final noTopo =
        _deslizar.offset > capa - CapaLegal.sobreposicao - _alturaTopo;
    if (noTopo != _tituloNoTopo) setState(() => _tituloNoTopo = noTopo);
  }

  /// Desce até ao ponto [i], que fica logo abaixo do topo de leitura.
  void _irPara(int i) {
    final ponto = _pontos[i].currentContext?.findRenderObject();
    if (ponto == null || !_deslizar.hasClients) return;
    final alvo =
        (RenderAbstractViewport.of(ponto).getOffsetToReveal(ponto, 0).offset -
                _alturaTopo -
                _folgaPonto)
            .clamp(0.0, _deslizar.position.maxScrollExtent);
    if (context.semMovimento) {
      _deslizar.jumpTo(alvo);
    } else {
      _deslizar
          .animateTo(alvo, duration: _irParaPonto, curve: Curves.easeInOutCubic)
          .ignore();
    }
  }

  /// Um link dentro do texto: outro texto nosso abre aqui; «como apagar a
  /// conta» abre o ecrã de apagar; o resto, no navegador.
  void _abrirLink(String endereco) {
    if (TextoLegal.doLink(endereco) case final outro?) {
      context.push(Rotas.legal(outro));
    } else if (endereco.startsWith('apagar-conta')) {
      context.push(Rotas.apagarConta);
    } else {
      ref.read(partilhaProvider).abrirLink(endereco).ignore();
    }
  }

  // Sem sessão a Capa; com ela, o router leva ao Início.
  void _voltar() => context.voltarOuIr(Rotas.capa);

  @override
  Widget build(BuildContext context) {
    final documento = ref.watch(textoLegalProvider(widget.texto));
    return switch (documento) {
      AsyncData(:final value) => _pagina(value),
      AsyncError() => _simples(
        ErroCarregar(
          onTentar: () => ref.invalidate(textoLegalProvider(widget.texto)),
        ),
      ),
      _ => _simples(const ACarregar()),
    };
  }

  /// Enquanto o texto se lê, ou se não se leu: só a seta.
  Widget _simples(Widget conteudo) {
    return Scaffold(
      backgroundColor: context.cores.fundo,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Margem.ecra),
              child: Topo(onVoltar: _voltar),
            ),
            Expanded(child: conteudo),
          ],
        ),
      ),
    );
  }

  Widget _pagina(DocumentoLegal documento) {
    while (_pontos.length < documento.pontos.length) {
      _pontos.add(GlobalKey());
    }
    final letraCapa = CoresLegal.de(context).letra(documento.cor);
    final iconesClaros = _tituloNoTopo
        ? context.escuro
        : letraCapa.computeLuminance() > 0.5;
    final fundo = context.cores.fundo;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: iconesClaros
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: fundo,
        body: Stack(
          children: [
            SingleChildScrollView(
              controller: _deslizar,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CapaLegal(
                    key: _capa,
                    titulo: widget.texto.titulo,
                    documento: documento,
                    onVoltar: _voltar,
                  ),
                  // A folha sobe por cima do fundo da capa.
                  Transform.translate(
                    offset: const Offset(0, -CapaLegal.sobreposicao),
                    child: _folha(documento),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: IgnorePointer(
                ignoring: !_tituloNoTopo,
                child: ExcludeSemantics(
                  excluding: !_tituloNoTopo,
                  child: AnimatedOpacity(
                    opacity: _tituloNoTopo ? 1 : 0,
                    duration: context.semMovimento
                        ? Duration.zero
                        : Movimento.tituloNoTopo,
                    child: _BarraLeitura(
                      titulo: widget.texto.titulo,
                      deslizar: _deslizar,
                      altura: _alturaBarra,
                      alturaLinha: _alturaLinha,
                      onVoltar: _voltar,
                    ),
                  ),
                ),
              ),
            ),
            // O texto esbate-se ao chegar ao fundo do ecrã.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 40,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [fundo.withValues(alpha: 0), fundo],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// A folha arredondada com o texto todo.
  Widget _folha(DocumentoLegal documento) {
    final numerado = documento.numerado;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.cores.fundo,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(CapaLegal.sobreposicao),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          Margem.ecra,
          28,
          Margem.ecra,
          56 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (documento.importa.isNotEmpty) ...[
              ImportaLegal(documento.importa),
              const SizedBox(height: 28),
            ],
            if (numerado)
              IndiceLegal(
                titulos: [for (final p in documento.pontos) p.titulo],
                onIr: _irPara,
              ),
            for (final (i, ponto) in documento.pontos.indexed)
              Padding(
                padding: EdgeInsets.only(
                  top: numerado ? 44 : (i == 0 ? 0 : 34),
                ),
                child: PontoLegalVista(
                  key: _pontos[i],
                  ponto: ponto,
                  numero: numerado ? i + 1 : null,
                  onLink: _abrirLink,
                ),
              ),
            if (widget.texto == TextoLegal.creditos) ...[
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerLeft,
                child: Botao.texto(
                  'Créditos das fotografias',
                  onTap: () => context.push(Rotas.creditos),
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Botao.texto(
                  'Licenças de programas',
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: 'Dondza',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// O topo de leitura (`3-politica-a-ler`): a seta, o título e, por baixo,
/// a linha laranja de 3 que mostra quanto já se leu.
class _BarraLeitura extends StatelessWidget {
  const _BarraLeitura({
    required this.titulo,
    required this.deslizar,
    required this.altura,
    required this.alturaLinha,
    required this.onVoltar,
  });

  final String titulo;
  final ScrollController deslizar;
  final double altura;
  final double alturaLinha;
  final VoidCallback onVoltar;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.cores.fundo,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: MediaQuery.paddingOf(context).top),
          SizedBox(
            height: altura,
            child: Padding(
              padding: const EdgeInsets.only(left: Margem.ecra - Topo.recuo),
              child: Row(
                children: [
                  BotaoIcone(
                    icone: Icones.voltar,
                    rotulo: 'Voltar',
                    onTap: onVoltar,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      titulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.letra.titulo.copyWith(fontSize: 17),
                    ),
                  ),
                  const SizedBox(width: Margem.ecra),
                ],
              ),
            ),
          ),
          SizedBox(
            height: alturaLinha,
            child: ColoredBox(
              color: CoresLegal.de(context).linha,
              child: ListenableBuilder(
                listenable: deslizar,
                builder: (context, _) => Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: _lido(deslizar),
                    heightFactor: 1,
                    child: const ColoredBox(color: CoresLegal.progresso),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Quanto já se leu, de 0 a 1.
  static double _lido(ScrollController deslizar) {
    if (!deslizar.hasClients) return 0;
    final posicao = deslizar.position;
    if (!posicao.hasContentDimensions || posicao.maxScrollExtent <= 0) {
      return 0;
    }
    return (posicao.pixels / posicao.maxScrollExtent).clamp(0.0, 1.0);
  }
}
