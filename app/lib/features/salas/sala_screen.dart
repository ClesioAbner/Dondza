import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/conta/controlador_conta.dart';
import '../../core/conta/perfil.dart';
import '../../core/partilha.dart';
import '../../design/design.dart';
import '../denuncias/widgets/folha_denuncia.dart';
import '../jogar/data/repositorio_amigos.dart';
import '../jogar/domain/jogador.dart';
import '../jogar/widgets/folha_pessoa.dart';
import 'controlador_jogo_grupo.dart';
import 'data/repositorio_salas.dart';
import 'domain/jogo_grupo.dart';
import 'domain/sala.dart';
import 'widgets/cartao_codigo_sala.dart';
import 'widgets/esqueleto_sala.dart';
import 'widgets/folha_jogo.dart';
import 'widgets/lista_sala.dart';

/// A sala (`6-sala-de-…`), ao vivo, num só ecrã: o jogo e «Mudar», o
/// cartão verde com o código e «Convidar», «Quantos jogam?» e quem está
/// «Na sala», por ordem de chegada. Só quem criou a sala muda o jogo e os
/// lugares e vê «Começar» (com 2 ou mais); os outros vêem «À espera que
/// Ayrton comece» (`6-sala-quem-entrou`). Quando o jogo começa, abre-se o
/// jogo. Cada um joga por si.
///
/// Só a lista de pessoas faz scroll; o código, os números e o botão ficam
/// parados. Com letra grande ou um ecrã baixo, a página toda faz scroll.
class EcraSala extends ConsumerStatefulWidget {
  const EcraSala({super.key, required this.codigo});

  final String codigo;

  @override
  ConsumerState<EcraSala> createState() => _EstadoSala();
}

class _EstadoSala extends ConsumerState<EcraSala> {
  /// O jogo a começar: só se pede uma vez.
  var _aComecar = false;

  RepositorioSalas get _repositorio => ref.read(repositorioSalasProvider);

  static const _semLigacao = 'Sem ligação. Tenta outra vez.';

  /// Abaixo desta altura, a página toda faz scroll.
  static const _alturaListaParada = 560.0;

  void _sair() {
    unawaited(_repositorio.sair(widget.codigo).catchError((Object _) {}));
    context.voltarOuIr(Rotas.jogar);
  }

  /// Corre [accao] no servidor; se falhar, avisa.
  Future<void> _pedir(Future<void> Function() accao) async {
    try {
      await accao();
    } on Object {
      if (mounted) avisarFalha(context, _semLigacao);
    }
  }

  Future<void> _copiar(Sala sala) async {
    await Clipboard.setData(ClipboardData(text: sala.codigo));
    if (mounted) avisarFalha(context, 'Código copiado');
  }

  /// «Convidar»: a partilha do Android, com o código e o link.
  Future<void> _convidar(Sala sala) async {
    try {
      await ref.read(partilhaProvider).partilhar(sala.convite);
    } on Object {
      if (mounted) avisarFalha(context, 'Não foi possível partilhar.');
    }
  }

  Future<void> _mudarJogo(Sala sala) async {
    final config = await abrirFolhaJogo(context, atual: sala.config);
    if (config == null || config == sala.config || !mounted) return;
    await _pedir(() => _repositorio.mudarJogo(widget.codigo, config));
  }

  /// A sala diz que começou: as perguntas e o jogo.
  Future<void> _jogar(Sala sala) async {
    if (_aComecar) return;
    _aComecar = true;
    try {
      await ref
          .read(controladorJogoGrupoProvider.notifier)
          .comecar(JogoDaSala(codigo: sala.codigo, config: sala.config));
      if (mounted) context.go(Rotas.jogoGrupo);
    } on Object {
      if (mounted) avisarFalha(context, _semLigacao);
    } finally {
      _aComecar = false;
    }
  }

  /// Tocar num colega: bloquear ou denunciar (ainda não são amigos).
  Future<void> _colega(Jogador jogador) async {
    final accao = await abrirFolhaPessoa(context, jogador, amigos: false);
    if (accao == null || !mounted) return;
    try {
      switch (accao) {
        case AccaoPessoa.denunciar:
          ref.read(escondidasProvider.notifier).esconder(jogador.id);
          await _repositorio.reportar(widget.codigo, jogador.id);
          if (mounted) avisarFalha(context, obrigadoDenuncia);
        case AccaoPessoa.bloquear:
          await _repositorio.bloquear(widget.codigo, jogador.id);
          if (mounted) avisarFalha(context, 'Bloqueaste ${jogador.nome}.');
        case AccaoPessoa.desafiar || AccaoPessoa.tirar:
          break;
      }
    } on Object {
      if (mounted) avisarFalha(context, _semLigacao);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = salaProvider(widget.codigo);
    ref.listen(provider, (_, proxima) {
      if (proxima.value case final sala? when sala.comecou) {
        unawaited(_jogar(sala));
      }
    });
    final perfil = ref.watch(contaProvider).perfil;
    final sala = ref.watch(provider);
    final titulo = switch (sala) {
      AsyncData(:final value) => 'Sala de ${_nome(value.anfitriao, perfil)}',
      _ => 'Sala',
    };
    final aCarregar = sala is AsyncLoading;
    final ecra = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Margem.abas),
          child: Topo(
            titulo: titulo,
            grande: true,
            rotulo: 'Sair da sala',
            onVoltar: _sair,
          ),
        ),
        Expanded(
          child: switch (sala) {
            AsyncData(:final value) => _corpo(value, perfil),
            AsyncError(:final error) =>
              error is SalaNaoEncontrada
                  ? const _SalaFechada()
                  : ErroCarregar(onTentar: () => ref.invalidate(provider)),
            _ => const SingleChildScrollView(
              physics: NeverScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(Margem.abas, 0, Margem.abas, 24),
              child: EsqueletoSala(),
            ),
          },
        ),
        if (sala case AsyncData(:final value))
          Padding(
            padding: const EdgeInsets.fromLTRB(Margem.ecra, 8, Margem.ecra, 8),
            child: value.souAnfitriao
                ? Botao(
                    'Começar',
                    onTap: value.podeComecar
                        ? () =>
                              _pedir(() => _repositorio.comecar(widget.codigo))
                        : null,
                  )
                : _AEspera(_nome(value.anfitriao, perfil)),
          )
        else if (aCarregar)
          const Padding(
            padding: EdgeInsets.fromLTRB(Margem.ecra, 8, Margem.ecra, 8),
            child: Esqueleto.botao(),
          ),
      ],
    );
    return Scaffold(
      backgroundColor: context.cores.fundo,
      body: SafeArea(child: aCarregar ? ZonaEsqueleto(child: ecra) : ecra),
    );
  }

  Widget _corpo(Sala sala, Perfil? perfil) {
    final cabeca = _Cabeca(
      sala: sala,
      onMudar: () => _mudarJogo(sala),
      onCopiar: () => _copiar(sala),
      onConvidar: () => _convidar(sala),
      onLugares: (n) =>
          _pedir(() => _repositorio.mudarLugares(widget.codigo, n)),
    );
    final lista = ListaSala(
      sala: sala,
      nome: (j) => _nome(j, perfil),
      onPessoa: _colega,
    );
    return LayoutBuilder(
      builder: (context, limites) {
        if (limites.maxHeight < _alturaListaParada) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(Margem.abas, 0, Margem.abas, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [cabeca, lista],
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Margem.abas),
              child: cabeca,
            ),
            Expanded(
              child: ListaQueEsbate(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    Margem.abas,
                    0,
                    Margem.abas,
                    24,
                  ),
                  child: lista,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Tu apareces com o teu primeiro nome.
  static String _nome(Jogador jogador, Perfil? perfil) =>
      jogador.souEu && perfil != null ? perfil.primeiroNome : jogador.nome;
}

/// O que fica parado: o jogo e «Mudar», o cartão do código, «Quantos
/// jogam?» (só para quem criou) e o título «Na sala» com «3 de 4».
class _Cabeca extends StatelessWidget {
  const _Cabeca({
    required this.sala,
    required this.onMudar,
    required this.onCopiar,
    required this.onConvidar,
    required this.onLugares,
  });

  final Sala sala;
  final VoidCallback onMudar;
  final VoidCallback onCopiar;
  final VoidCallback onConvidar;
  final ValueChanged<int> onLugares;

  @override
  Widget build(BuildContext context) {
    final anfitriao = sala.souAnfitriao;
    final cinzento = context.letra.corpo.copyWith(
      fontSize: 17,
      color: context.cores.textoSecundario,
    );
    final seccao = context.letra.titulo.copyWith(fontSize: 22);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: Altura.toque,
          child: Row(
            children: [
              Expanded(child: Text(sala.config.resumo, style: cinzento)),
              if (anfitriao)
                Tocavel(
                  onTap: onMudar,
                  rotulo: 'Mudar o jogo',
                  child: SizedBox(
                    height: Altura.toque,
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        'Mudar',
                        style: context.letra.botao.copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: context.cores.verde,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        CartaoCodigoSala(
          codigo: sala.textoCodigo,
          onCopiar: onCopiar,
          onConvidar: sala.cheia ? null : onConvidar,
        ),
        if (anfitriao) ...[
          const SizedBox(height: 22),
          Semantics(header: true, child: Text('Quantos jogam?', style: seccao)),
          const SizedBox(height: 12),
          Segmentos.claro(
            tamanhoLetra: 19,
            opcoes: [
              for (final n in Sala.opcoesLugares)
                Segmento(
                  '$n',
                  // Não se pode escolher menos do que quem já entrou.
                  bloqueado: !sala.cabe(n),
                  rotulo: '$n lugares',
                ),
            ],
            escolhida: Sala.opcoesLugares.indexOf(sala.lugares),
            onEscolher: (i) => onLugares(Sala.opcoesLugares[i]),
          ),
        ],
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text('Na sala', style: seccao),
              ),
            ),
            Text(
              '${sala.jogadores.length} de ${sala.lugares}',
              style: cinzento,
            ),
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

/// Quem não criou a sala espera por quem a criou.
class _AEspera extends StatelessWidget {
  const _AEspera(this.anfitriao);

  final String anfitriao;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Altura.botao,
      child: Center(
        child: Text(
          'À espera que $anfitriao comece',
          textAlign: TextAlign.center,
          style: context.letra.corpo.copyWith(
            fontSize: 17,
            color: context.cores.textoSecundario,
          ),
        ),
      ),
    );
  }
}

/// Quem criou a sala fechou-a (ou o código já não existe).
class _SalaFechada extends StatelessWidget {
  const _SalaFechada();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: Margem.ecra),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Imagem('masc_pensa.png', largura: 120, altura: 120),
          SizedBox(height: 16),
          TituloEcra('Esta sala já fechou', centrado: true),
          SizedBox(height: 8),
          SubtituloEcra(
            'Cria outra ou entra com um código novo.',
            centrado: true,
          ),
        ],
      ),
    );
  }
}
