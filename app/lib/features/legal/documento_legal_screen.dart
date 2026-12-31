import 'package:flutter/rendering.dart';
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
import 'widgets/esqueleto_pagina_legal.dart';
import 'widgets/pagina_com_capa.dart';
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
  final _pontos = <GlobalKey>[];

  /// Tocar num ponto do índice desce até lá neste tempo.
  static const _irParaPonto = Duration(milliseconds: 300);

  /// O espaço entre o topo de leitura e o ponto, depois de descer.
  static const _folgaPonto = 12.0;

  @override
  void dispose() {
    _deslizar.dispose();
    super.dispose();
  }

  /// Desce até ao ponto [i], que fica logo abaixo do topo de leitura.
  void _irPara(int i) {
    final ponto = _pontos[i].currentContext?.findRenderObject();
    if (ponto == null || !_deslizar.hasClients) return;
    final alvo =
        (RenderAbstractViewport.of(ponto).getOffsetToReveal(ponto, 0).offset -
                PaginaComCapa.alturaTopo(context) -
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
      AsyncError() => PaginaSimples(
        onVoltar: _voltar,
        child: ErroCarregar(
          onTentar: () => ref.invalidate(textoLegalProvider(widget.texto)),
        ),
      ),
      _ => EsqueletoPaginaLegal(onVoltar: _voltar),
    };
  }

  Widget _pagina(DocumentoLegal documento) {
    while (_pontos.length < documento.pontos.length) {
      _pontos.add(GlobalKey());
    }
    final numerado = documento.numerado;
    return PaginaComCapa(
      titulo: widget.texto.titulo,
      cor: documento.cor,
      deslizar: _deslizar,
      onVoltar: _voltar,
      capa: CapaLegal.doTexto(
        documento,
        titulo: widget.texto.titulo,
        onVoltar: _voltar,
      ),
      folha: Column(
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
              padding: EdgeInsets.only(top: numerado ? 44 : (i == 0 ? 0 : 34)),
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
    );
  }
}

/// Enquanto o texto se lê, ou se não se leu: só a seta e o [child].
class PaginaSimples extends StatelessWidget {
  const PaginaSimples({super.key, required this.onVoltar, required this.child});

  final VoidCallback onVoltar;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.cores.fundo,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Margem.ecra),
              child: Topo(onVoltar: onVoltar),
            ),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}
