import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import '../denuncias/denunciar.dart';
import '../denuncias/domain/denuncia.dart';
import 'controlador_estudo.dart';
import 'domain/estudo.dart';
import 'domain/sessao_estudo.dart';
import 'widgets/excerto_documento.dart';
import 'widgets/pergunta_escolha.dart';
import 'widgets/pergunta_escrita.dart';
import 'widgets/redirecionar.dart';

/// A sessão de estudo (`11-sessao-de-estudo`, de `5` a `10`): as perguntas
/// feitas só com o que está no documento. Escolher: tocar → «Confirmar» →
/// a folha com o pedaço da página. Escrever: «Comparar com o documento» →
/// as ideias. A bandeirinha diz «Há um erro nesta pergunta». Depois da
/// última, o resultado.
class EcraEstudo extends ConsumerStatefulWidget {
  const EcraEstudo({super.key, required this.documento, this.revisao = false});

  final String documento;

  /// «Marrar as que falhei»: só as erradas.
  final bool revisao;

  @override
  ConsumerState<EcraEstudo> createState() => _EstadoEstudo();
}

class _EstadoEstudo extends ConsumerState<EcraEstudo> {
  /// A acabar: outro toque não acaba outra vez.
  var _aAcabar = false;

  /// O que se escreve na pergunta de escrever em jogo.
  final _escrita = TextEditingController();

  PedidoSessao get _pedido =>
      (documento: widget.documento, revisao: widget.revisao);

  ControladorEstudo get _controlador =>
      ref.read(controladorEstudoProvider(_pedido).notifier);

  @override
  void dispose() {
    _escrita.dispose();
    super.dispose();
  }

  void _sair() => context.voltarOuIr(Rotas.estudar);

  Future<void> _verificar() async {
    FocusManager.instance.primaryFocus?.unfocus();
    try {
      await _controlador.verificar();
    } on Object {
      if (mounted) avisarFalha(context, 'Sem ligação. Tenta outra vez.');
    }
  }

  /// «Próxima»: a seguinte, ou o resultado.
  Future<void> _seguinte(SessaoEstudo sessao) async {
    _escrita.clear();
    if (sessao.indice < sessao.perguntas.length - 1) {
      _controlador.seguinte();
      return;
    }
    await _acabar();
  }

  Future<void> _acabar() async {
    if (_aAcabar) return;
    _aAcabar = true;
    try {
      await _controlador.terminar();
      if (mounted) context.go(Rotas.estudoFim(widget.documento));
    } on Object {
      _aAcabar = false;
      if (mounted) avisarFalha(context, 'Sem ligação. Tenta outra vez.');
    }
  }

  /// «Há um erro nesta pergunta». «É ofensiva» esconde-a logo.
  Future<void> _denunciar(SessaoEstudo sessao) => denunciarPergunta(
    context,
    ref,
    idPergunta: sessao.atual.id,
    enunciado: sessao.atual.enunciado,
    origem: OrigemDenuncia.documento,
    onOfensiva: () => unawaited(_esconder()),
  );

  Future<void> _esconder() async {
    _escrita.clear();
    await _controlador.esconder();
    final sessao = ref.read(controladorEstudoProvider(_pedido)).value;
    if (sessao != null && sessao.terminada && mounted) await _acabar();
  }

  Future<void> _pedirDica() async {
    try {
      await _controlador.pedirDica();
    } on Object {
      if (mounted) avisarFalha(context, 'Sem ligação. Tenta outra vez.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final sessao = ref.watch(controladorEstudoProvider(_pedido));
    return Scaffold(
      backgroundColor: context.cores.fundo,
      body: SafeArea(
        bottom: false,
        child: switch (sessao) {
          AsyncError(error: DocumentoInexistente()) => const Redirecionar(
            Rotas.estudar,
          ),
          AsyncData(:final value) when value.terminada =>
            // Sem perguntas (todas certas ou escondidas): o resultado.
            _Acabar(onAcabar: _acabar),
          AsyncData(:final value) => _sessao(value),
          AsyncError() => ErroCarregar(
            onTentar: () => ref.invalidate(controladorEstudoProvider(_pedido)),
          ),
          _ => EsqueletoPergunta(onSair: _sair),
        },
      ),
    );
  }

  Widget _sessao(SessaoEstudo sessao) {
    final pergunta = sessao.atual;
    final correcaoAberta = sessao.correcaoAberta;
    final Widget corpo;
    final Widget baixo;
    if (!pergunta.aberta) {
      corpo = PerguntaEscolha(
        sessao: sessao,
        onEscolher: sessao.verificada
            ? null
            : (opcao) {
                HapticFeedback.selectionClick();
                _controlador.escolher(opcao);
              },
      );
      baixo = switch (sessao.correcao) {
        final correcao? => _Correccao(
          key: ValueKey('correccao-${pergunta.id}-${sessao.indice}'),
          correcao: correcao,
          opcoes: pergunta.opcoes,
          repeticao: sessao.repeticao,
          onSeguinte: () => _seguinte(sessao),
          onErro: () => _denunciar(sessao),
        ),
        null => _Rodape(
          child: Botao(
            'Confirmar',
            onTap: sessao.podeVerificar ? _verificar : null,
          ),
        ),
      };
    } else if (correcaoAberta == null) {
      corpo = PerguntaEscrita(
        sessao: sessao,
        controlador: _escrita,
        onEscrever: _controlador.escrever,
        dicasHoje: _controlador.dicasHoje,
        onPedirDica: _pedirDica,
      );
      baixo = _Rodape(
        child: Botao(
          'Comparar com o documento',
          onTap: sessao.podeVerificar ? _verificar : null,
        ),
      );
    } else {
      corpo = ComparacaoEscrita(sessao: sessao, correcao: correcaoAberta);
      baixo = _Rodape(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Botao.texto(
              'Não concordo com a correcção',
              onTap: () => unawaited(_controlador.discordar()),
            ),
            const SizedBox(height: 4),
            Botao('Próxima', onTap: () => _seguinte(sessao)),
          ],
        ),
      );
    }
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) _sair();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8, right: 20),
            child: _Topo(sessao: sessao, onSair: _sair),
          ),
          Expanded(child: corpo),
          baixo,
        ],
      ),
    );
  }
}

/// A barra: um traço por pergunta até 15; acima disso, contínua.
class _Topo extends StatelessWidget {
  const _Topo({required this.sessao, required this.onSair});

  final SessaoEstudo sessao;
  final VoidCallback onSair;

  @override
  Widget build(BuildContext context) {
    final total = sessao.total;
    final marcas = sessao.marcas;
    if (total > RegrasEstudo.marcasAte) {
      return TopoJogo(
        progresso: marcas.length / total,
        numero: sessao.numero,
        total: total,
        onSair: onSair,
      );
    }
    return TopoMarra(
      marcas: [
        for (var i = 0; i < total; i++)
          if (i < marcas.length)
            marcas[i] ? MarcaPergunta.certa : MarcaPergunta.errada
          else if (i == marcas.length)
            MarcaPergunta.actual
          else
            MarcaPergunta.porFazer,
      ],
      numero: sessao.numero,
      onSair: onSair,
    );
  }
}

/// O botão de baixo, acima da barra de gestos.
class _Rodape extends StatelessWidget {
  const _Rodape({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(Margem.ecra, 8, Margem.ecra, 8),
      child: child,
    ),
  );
}

/// A folha de baixo (`7-certa`, `8-errada`): certa ou a certa, e o pedaço
/// da página onde está a resposta.
class _Correccao extends StatelessWidget {
  const _Correccao({
    super.key,
    required this.correcao,
    required this.opcoes,
    required this.repeticao,
    required this.onSeguinte,
    required this.onErro,
  });

  final CorrecaoEstudo correcao;
  final List<String> opcoes;

  /// A que voltou no fim: não volta outra vez.
  final bool repeticao;
  final VoidCallback onSeguinte;
  final VoidCallback onErro;

  @override
  Widget build(BuildContext context) {
    final certa = correcao.certa;
    final indice = correcao.correcao.indiceCerto;
    final excerto = correcao.excerto;
    return PainelCorreccao(
      certa: certa,
      titulo: certa
          ? 'Certa.'
          : 'Era ${indice < opcoes.length ? opcoes[indice] : ''}.',
      texto: certa
          ? correcao.explicacao ?? ''
          : repeticao
          ? correcao.explicacao ?? ''
          : 'Esta volta a aparecer no fim da sessão.',
      anexo: excerto == null ? null : ExcertoDoDocumento(excerto),
      botao: certa ? 'Próxima' : 'Percebi, próxima',
      onBotao: onSeguinte,
      onErro: onErro,
    );
  }
}

/// Uma sessão sem perguntas acaba logo.
class _Acabar extends StatefulWidget {
  const _Acabar({required this.onAcabar});

  final VoidCallback onAcabar;

  @override
  State<_Acabar> createState() => _EstadoAcabar();
}

class _EstadoAcabar extends State<_Acabar> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.onAcabar());
  }

  @override
  // Já vai para o resultado: o fundo, sem nada por cima.
  Widget build(BuildContext context) => const SizedBox.shrink();
}
