import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/partilha.dart';
import '../../design/design.dart';
import '../jogar/domain/jogador.dart';
import 'controlador_jogo_grupo.dart';
import 'data/repositorio_salas.dart';
import 'domain/jogo_grupo.dart';
import 'domain/sala.dart';
import 'widgets/folha_jogador.dart';
import 'widgets/vaga_jogador.dart';

/// Sala: a sala de espera, ao vivo. O código para partilhar, quem já entrou
/// (tocar num colega abre a folha do Jogador) e «Começar jogo», só para
/// quem criou a sala. Quando o jogo começa, abre-se o jogo.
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

  void _sair() {
    unawaited(_repositorio.sair(widget.codigo).catchError((Object _) {}));
    context.popOrGo(Rotas.criarSala);
  }

  Future<void> _partilhar(Sala sala, {required bool noWhatsApp}) async {
    try {
      await ref
          .read(partilhaProvider)
          .partilhar(sala.convite, noWhatsApp: noWhatsApp);
    } on Object {
      if (mounted) avisarFalha(context, 'Não foi possível partilhar.');
    }
  }

  /// «Começar jogo» (quem criou a sala): a sala avisa todos.
  Future<void> _pedirInicio() async {
    try {
      await _repositorio.comecar(widget.codigo);
    } on Object {
      if (mounted) avisarFalha(context, 'Sem ligação. Tenta outra vez.');
    }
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
      if (mounted) avisarFalha(context, 'Sem ligação. Tenta outra vez.');
    } finally {
      _aComecar = false;
    }
  }

  Future<void> _colega(Jogador jogador) async {
    final accao = await abrirFolhaJogador(context, jogador);
    if (accao == null || !mounted) return;
    try {
      switch (accao) {
        case AccaoJogador.reportar:
          await _repositorio.reportar(widget.codigo, jogador.id);
          if (mounted) avisarFalha(context, 'Obrigado. Vamos rever.');
        case AccaoJogador.bloquear:
          await _repositorio.bloquear(widget.codigo, jogador.id);
          if (mounted) avisarFalha(context, 'Bloqueaste ${jogador.nome}.');
      }
    } on Object {
      if (mounted) avisarFalha(context, 'Sem ligação. Tenta outra vez.');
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
    final sala = ref.watch(provider);
    return switch (sala) {
      AsyncData(:final value) => _salaDeEspera(value),
      AsyncError(:final error) => EcraPasso(
        titulo: 'Sala de espera',
        onVoltar: _sair,
        filhos: [
          Expanded(
            child: error is SalaNaoEncontrada
                ? const _SalaFechada()
                : ErroCarregar(onTentar: () => ref.invalidate(provider)),
          ),
        ],
      ),
      _ => EcraPasso(
        titulo: 'Sala de espera',
        onVoltar: _sair,
        filhos: const [Expanded(child: ACarregar())],
      ),
    };
  }

  Widget _salaDeEspera(Sala sala) {
    final vazios = Sala.lugares - sala.jogadores.length;
    return EcraPasso(
      titulo: 'Sala de espera',
      onVoltar: _sair,
      filhos: [
        const SizedBox(height: 12),
        _CartaoCodigo(
          sala: sala,
          onPartilhar: () => _partilhar(sala, noWhatsApp: true),
        ).entrar(context),
        const SizedBox(height: 18),
        Semantics(
          header: true,
          child: Text(
            '${sala.jogadores.length} de ${Sala.lugares} jogadores',
            style: Letra.contador.copyWith(color: Cor.textoSecundario),
          ),
        ),
        const SizedBox(height: 16),
        // Com a letra grande, os lugares descem para outra linha.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          runSpacing: 12,
          children: [
            for (final (i, jogador) in sala.jogadores.indexed)
              VagaJogador(
                jogador: jogador,
                cor: VagaJogador.cores[i % VagaJogador.cores.length],
                onTap: jogador.souEu ? null : () => _colega(jogador),
              ).surgir(context),
            for (var i = 0; i < vazios; i++)
              VagaJogador.convidar(
                onTap: () => _partilhar(sala, noWhatsApp: false),
              ),
          ],
        ),
        const Spacer(),
      ],
      rodape: sala.souAnfitriao
          ? Botao(
              'Começar jogo',
              relevo: true,
              onTap: sala.podeComecar ? _pedirInicio : null,
            )
          : Botao('À espera de ${sala.anfitriao.nome}…', onTap: null),
    );
  }
}

/// O cartão do código: «Código da sala», «482 915» e «Partilhar no
/// WhatsApp». O cartão inteiro partilha (alvo grande).
class _CartaoCodigo extends StatelessWidget {
  const _CartaoCodigo({required this.sala, required this.onPartilhar});

  /// Os textos de 13 ficam numa linha da letra de 16 (a do cartão no HTML).
  static const _linha = 16 * Letra.alturaNormal / 13;

  final Sala sala;
  final VoidCallback onPartilhar;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onPartilhar,
      rotulo:
          'Código da sala: ${sala.codigo.split('').join(' ')}. '
          'Partilhar no WhatsApp',
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: CorExtra.branco,
          borderRadius: BorderRadius.circular(Raio.cartao),
          boxShadow: Sombra.cartao,
        ),
        child: Column(
          children: [
            Text('Código da sala', style: Letra.apoio.copyWith(height: _linha)),
            const SizedBox(height: 6),
            Text(
              sala.textoCodigo,
              style: Letra.destaque.copyWith(
                fontSize: 48,
                letterSpacing: 48 * 0.08,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Partilhar no WhatsApp',
              style: Letra.contador.copyWith(color: Cor.verde, height: _linha),
            ),
          ],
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
    return const Column(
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
    );
  }
}
