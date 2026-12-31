import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import 'capa_legal.dart';

/// A página dos textos legais e dos agradecimentos: a [capa] em cima e,
/// numa folha arredondada que sobe por cima dela, a [folha]. Quando a capa
/// sai do ecrã, o [titulo] passa para o topo, com a linha laranja de 3 que
/// mostra quanto já se leu (`3-politica-a-ler`). Em baixo, o texto
/// esbate-se.
class PaginaComCapa extends StatefulWidget {
  const PaginaComCapa({
    super.key,
    required this.titulo,
    required this.cor,
    required this.capa,
    required this.folha,
    required this.deslizar,
    required this.onVoltar,
  });

  final String titulo;

  /// A cor da capa (os ícones da barra de estado seguem-na).
  final CorCapa cor;
  final CapaLegal capa;
  final Widget folha;

  /// Quem abre a página guarda o deslizar, para poder descer até um ponto.
  final ScrollController deslizar;
  final VoidCallback onVoltar;

  /// O topo de leitura: a linha da seta e a linha laranja.
  static const alturaBarra = 56.0;
  static const alturaLinha = 3.0;

  /// A altura do topo de leitura, com a barra de estado.
  static double alturaTopo(BuildContext context) =>
      MediaQuery.paddingOf(context).top + alturaBarra + alturaLinha;

  @override
  State<PaginaComCapa> createState() => _EstadoPagina();
}

class _EstadoPagina extends State<PaginaComCapa> {
  final _capa = GlobalKey();

  /// A capa já saiu do ecrã: o título está no topo.
  var _tituloNoTopo = false;

  @override
  void initState() {
    super.initState();
    widget.deslizar.addListener(_aoDeslizar);
  }

  @override
  void didUpdateWidget(PaginaComCapa antigo) {
    super.didUpdateWidget(antigo);
    if (antigo.deslizar != widget.deslizar) {
      antigo.deslizar.removeListener(_aoDeslizar);
      widget.deslizar.addListener(_aoDeslizar);
    }
  }

  @override
  void dispose() {
    widget.deslizar.removeListener(_aoDeslizar);
    super.dispose();
  }

  void _aoDeslizar() {
    final capa = _capa.currentContext?.size?.height;
    if (capa == null) return;
    final noTopo =
        widget.deslizar.offset >
        capa - CapaLegal.sobreposicao - PaginaComCapa.alturaTopo(context);
    if (noTopo != _tituloNoTopo) setState(() => _tituloNoTopo = noTopo);
  }

  @override
  Widget build(BuildContext context) {
    final letraCapa = CoresLegal.de(context).letra(widget.cor);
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
              controller: widget.deslizar,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  KeyedSubtree(key: _capa, child: widget.capa),
                  // A folha sobe por cima do fundo da capa.
                  Transform.translate(
                    offset: const Offset(0, -CapaLegal.sobreposicao),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: fundo,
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
                        child: widget.folha,
                      ),
                    ),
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
                      titulo: widget.titulo,
                      deslizar: widget.deslizar,
                      onVoltar: widget.onVoltar,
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
}

/// O topo de leitura (`3-politica-a-ler`): a seta, o título e, por baixo,
/// a linha laranja de 3 que mostra quanto já se leu.
class _BarraLeitura extends StatelessWidget {
  const _BarraLeitura({
    required this.titulo,
    required this.deslizar,
    required this.onVoltar,
  });

  final String titulo;
  final ScrollController deslizar;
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
            height: PaginaComCapa.alturaBarra,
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
            height: PaginaComCapa.alturaLinha,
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
