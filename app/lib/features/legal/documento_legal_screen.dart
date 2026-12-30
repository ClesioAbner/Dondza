import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/partilha.dart';
import '../../design/design.dart';
import 'texto_legal.dart';

/// Um texto legal (`7-politica`), com ar de página de livro: o título em
/// 34/800, o texto em 16,5 com linhas de 26 e margens de 24, sem caixas de
/// cor, vistos, ícones nem imagens. Abre com o resumo e o índice; tocar num
/// ponto desce até lá. Ao descer (`7-politica-a-ler`), o título passa para
/// o topo. Abre-se com ou sem sessão (a criação da conta mostra-o por
/// cima, sem perder o que já se escreveu).
class EcraDocumentoLegal extends ConsumerStatefulWidget {
  const EcraDocumentoLegal(this.texto, {super.key});

  final TextoLegal texto;

  @override
  ConsumerState<EcraDocumentoLegal> createState() => _EstadoDocumento();
}

class _EstadoDocumento extends ConsumerState<EcraDocumentoLegal> {
  final _deslizar = ScrollController();

  /// O título já saiu de vista: aparece no topo.
  var _tituloNoTopo = false;

  /// Até onde se desce antes de o título passar para o topo.
  static const _alturaTitulo = 96.0;

  final _seccoes = <GlobalKey>[];

  @override
  void initState() {
    super.initState();
    _deslizar.addListener(() {
      final noTopo = _deslizar.offset > _alturaTitulo;
      if (noTopo != _tituloNoTopo) setState(() => _tituloNoTopo = noTopo);
    });
  }

  @override
  void dispose() {
    _deslizar.dispose();
    super.dispose();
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

  @override
  Widget build(BuildContext context) {
    final documento = ref.watch(textoLegalProvider(widget.texto));
    return Scaffold(
      backgroundColor: Cor.fundo,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Topo(
              titulo: _tituloNoTopo ? widget.texto.titulo : null,
              // Sem sessão a Capa; com ela, o router leva ao Início.
              onVoltar: () => context.voltarOuIr(Rotas.capa),
            ),
            Expanded(
              child: switch (documento) {
                AsyncData(:final value) => _pagina(value),
                AsyncError() => ErroCarregar(
                  onTentar: () =>
                      ref.invalidate(textoLegalProvider(widget.texto)),
                ),
                _ => const ACarregar(),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _pagina(DocumentoLegal documento) {
    while (_seccoes.length < documento.seccoes.length) {
      _seccoes.add(GlobalKey());
    }
    return SingleChildScrollView(
      controller: _deslizar,
      padding: const EdgeInsets.fromLTRB(
        Margem.ecra,
        8,
        Margem.ecra,
        Margem.ecra * 2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(documento.titulo, style: _Livro.titulo),
          ),
          if (documento.vigor.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(documento.vigor, style: _Livro.vigor),
          ],
          for (final paragrafo in documento.resumo) ...[
            const SizedBox(height: 22),
            _Paragrafo(paragrafo, _Livro.resumo, onLink: _abrirLink),
          ],
          if (documento.seccoes.isNotEmpty) ...[
            const SizedBox(height: 26),
            for (final (i, seccao) in documento.seccoes.indexed)
              _LinhaIndice(
                numero: i + 1,
                titulo: seccao.titulo,
                ultima: i == documento.seccoes.length - 1,
                onTap: () => Scrollable.ensureVisible(
                  _seccoes[i].currentContext!,
                  duration: context.semMovimento
                      ? Duration.zero
                      : Movimento.transicao,
                ),
              ),
          ],
          for (final (i, seccao) in documento.seccoes.indexed) ...[
            SizedBox(key: _seccoes[i], height: 34),
            Semantics(
              header: true,
              child: Text('${i + 1}. ${seccao.titulo}', style: _Livro.parte),
            ),
            for (final paragrafo in seccao.paragrafos) ...[
              const SizedBox(height: 12),
              _Paragrafo(paragrafo, _Livro.texto, onLink: _abrirLink),
            ],
          ],
          if (widget.texto == TextoLegal.creditos) ...[
            const SizedBox(height: 34),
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

/// As medidas da página de livro.
abstract final class _Livro {
  static final titulo = Letra.tituloAba.copyWith(
    fontSize: 34,
    height: 1.1,
    letterSpacing: -1.2,
  );
  static final vigor = Letra.corpo.copyWith(
    fontSize: 16,
    color: Cor.textoSecundario,
  );
  static final resumo = Letra.corpo.copyWith(
    fontSize: 19,
    height: 1.5,
    color: Cor.texto,
  );
  static final parte = Letra.tituloAba.copyWith(
    fontSize: 21,
    height: 1.3,
    letterSpacing: -0.4,
  );

  /// 16,5 com linhas de 26.
  static final texto = Letra.corpo.copyWith(
    fontSize: 16.5,
    height: 26 / 16.5,
    color: Cor.texto,
  );
}

/// A seta e, ao descer, o título do texto, com um traço por baixo.
class _Topo extends StatelessWidget {
  const _Topo({required this.titulo, required this.onVoltar});

  final String? titulo;
  final VoidCallback onVoltar;

  @override
  Widget build(BuildContext context) {
    final titulo = this.titulo;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: titulo == null ? const Color(0x00000000) : Cor.linha,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Margem.ecra - Topo.recuo,
          4,
          Margem.ecra,
          4,
        ),
        child: Row(
          children: [
            BotaoIcone(icone: Icones.voltar, rotulo: 'Voltar', onTap: onVoltar),
            if (titulo != null) ...[
              const SizedBox(width: 6),
              Expanded(
                child: ExcludeSemantics(
                  child: Text(
                    titulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Letra.titulo.copyWith(fontSize: 19),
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

/// Uma linha do índice: o número e o título, com um traço fino por baixo.
class _LinhaIndice extends StatelessWidget {
  const _LinhaIndice({
    required this.numero,
    required this.titulo,
    required this.ultima,
    required this.onTap,
  });

  final int numero;
  final String titulo;
  final bool ultima;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      rotulo: 'Ir para $numero, $titulo',
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        decoration: BoxDecoration(
          border: ultima
              ? null
              : const Border(bottom: BorderSide(color: Cor.linha)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 40,
              child: Text(
                '$numero',
                style: _Livro.texto.copyWith(color: Cor.textoSecundario),
              ),
            ),
            Expanded(
              child: Text(titulo, style: _Livro.texto.copyWith(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Um parágrafo, com os links a verde e sublinhados (tocar abre-os).
class _Paragrafo extends StatefulWidget {
  const _Paragrafo(this.paragrafo, this.estilo, {required this.onLink});

  final Paragrafo paragrafo;
  final TextStyle estilo;
  final ValueChanged<String> onLink;

  @override
  State<_Paragrafo> createState() => _EstadoParagrafo();
}

class _EstadoParagrafo extends State<_Paragrafo> {
  /// Um reconhecedor por link, criado uma vez e largado no fim.
  late final _toques = <TapGestureRecognizer?>[
    for (final pedaco in widget.paragrafo)
      switch (pedaco.link) {
        final link? =>
          TapGestureRecognizer()..onTap = () => widget.onLink(link),
        null => null,
      },
  ];

  @override
  void dispose() {
    for (final toque in _toques) {
      toque?.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: widget.estilo,
        children: [
          for (final (i, pedaco) in widget.paragrafo.indexed)
            TextSpan(
              text: pedaco.texto,
              recognizer: _toques[i],
              style: switch (pedaco) {
                Pedaco(link: _?) => const TextStyle(
                  color: Cor.verdeEscuro,
                  decoration: TextDecoration.underline,
                ),
                Pedaco(negrito: true) => const TextStyle(
                  fontWeight: FontWeight.w700,
                ),
                _ => null,
              },
            ),
        ],
      ),
    );
  }
}
