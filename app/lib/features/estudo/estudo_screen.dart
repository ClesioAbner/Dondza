import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import 'controlador_estudo.dart';
import 'domain/sessao_estudo.dart';
import 'widgets/linha_ia.dart';
import 'widgets/redirecionar.dart';
import 'widgets/resposta_aberta.dart';

/// QuizDoc e Aberta: as perguntas geradas de um documento, em ecrã inteiro
/// e fundo branco. Escolha múltipla: escolher → Verificar → Continuar.
/// Aberta: escrever → Comparar resposta → Continuar. Cada pergunta tem
/// «Reportar». Depois da última, o FimEstudo.
class EcraEstudo extends ConsumerStatefulWidget {
  const EcraEstudo({super.key, required this.documento, this.revisao = false});

  final String documento;

  /// «Rever erros»: só as erradas.
  final bool revisao;

  @override
  ConsumerState<EcraEstudo> createState() => _EstadoEstudo();
}

class _EstadoEstudo extends ConsumerState<EcraEstudo> {
  /// A acabar: outro toque não acaba outra vez.
  var _aAcabar = false;

  PedidoSessao get _pedido =>
      (documento: widget.documento, revisao: widget.revisao);

  ControladorEstudo get _controlador =>
      ref.read(controladorEstudoProvider(_pedido).notifier);

  void _sair() => context.voltarOuIr(Rotas.estudar);

  Future<void> _verificar() async {
    try {
      await _controlador.verificar();
    } on Object {
      if (mounted) avisarFalha(context, 'Sem ligação. Tenta outra vez.');
    }
  }

  /// «Continuar» (ou depois de reportar): a seguinte, ou o fim.
  Future<void> _seguinte(SessaoEstudo sessao, {bool saltar = false}) async {
    if (sessao.indice < sessao.perguntas.length - 1) {
      saltar ? _controlador.saltar() : _controlador.seguinte();
      return;
    }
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

  /// Reportar e Reportado. Com a pergunta reportada, passa à seguinte.
  Future<void> _reportar(SessaoEstudo sessao) async {
    final reportada = await context.push<bool>(
      Rotas.estudoReportar(widget.documento, sessao.atual.id),
    );
    if (reportada == true && mounted) {
      await _seguinte(sessao, saltar: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sessao = ref.watch(controladorEstudoProvider(_pedido));
    return Scaffold(
      backgroundColor: CorExtra.branco,
      body: SafeArea(
        child: switch (sessao) {
          AsyncError(error: DocumentoInexistente()) => const Redirecionar(
            Rotas.estudar,
          ),
          AsyncData(:final value) when value.terminada =>
            // Sem perguntas (todas certas ou reportadas): o fim.
            _Acabar(onAcabar: () => _seguinte(value)),
          AsyncData(:final value) => _Pergunta(
            sessao: value,
            controlador: _controlador,
            onSair: _sair,
            onVerificar: _verificar,
            onContinuar: () => _seguinte(value),
            onReportar: () => _reportar(value),
          ),
          AsyncError() => ErroCarregar(
            onTentar: () => ref.invalidate(controladorEstudoProvider(_pedido)),
          ),
          _ => const ACarregar(),
        },
      ),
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
  Widget build(BuildContext context) => const ACarregar();
}

class _Pergunta extends StatelessWidget {
  const _Pergunta({
    required this.sessao,
    required this.controlador,
    required this.onSair,
    required this.onVerificar,
    required this.onContinuar,
    required this.onReportar,
  });

  final SessaoEstudo sessao;
  final ControladorEstudo controlador;
  final VoidCallback onSair;
  final VoidCallback onVerificar;
  final VoidCallback onContinuar;
  final VoidCallback onReportar;

  /// O × tem `margin-left: -12px`.
  static const _recuoSair = 12.0;

  @override
  Widget build(BuildContext context) {
    final pergunta = sessao.atual;
    final escolher = sessao.verificada ? null : controlador.escolher;
    final linhaIa = LinhaIa(pagina: pergunta.pagina, onReportar: onReportar);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: Margem.ecra - _recuoSair,
            right: Margem.ecra,
          ),
          // A barra conta a pergunta em jogo («3/10» a 30 %).
          child: TopoJogo(
            progresso: sessao.numero / sessao.total,
            numero: sessao.numero,
            total: sessao.total,
            onSair: onSair,
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: Margem.ecra),
            child: Column(
              // Uma pergunta nova entra de novo.
              key: ValueKey(pergunta.id),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: pergunta.aberta ? 12 : 28),
                Semantics(
                  header: true,
                  child: Text(pergunta.enunciado, style: Letra.pergunta),
                ).entrar(context),
                if (pergunta.aberta) ...[
                  const SizedBox(height: 16),
                  RespostaAberta(sessao: sessao, controlador: controlador),
                  const SizedBox(height: 8),
                  linhaIa,
                  if (sessao.correcaoAberta case final correcao?)
                    RespostaDocumento(correcao: correcao),
                ] else ...[
                  const SizedBox(height: 28),
                  for (final (i, opcao) in pergunta.opcoes.indexed) ...[
                    if (i > 0) const SizedBox(height: 12),
                    OpcaoResposta.estudo(
                      texto: opcao,
                      estado: sessao.estadoDe(i),
                      onTap: escolher == null ? null : () => escolher(i),
                    ),
                  ],
                  const SizedBox(height: 8),
                  linhaIa,
                ],
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Margem.ecra, 8, Margem.ecra, 8),
          child: sessao.verificada
              ? Botao('Continuar', onTap: onContinuar)
              : Botao(
                  pergunta.aberta ? 'Comparar resposta' : 'Verificar',
                  onTap: sessao.podeVerificar ? onVerificar : null,
                ),
        ),
      ],
    );
  }
}

/// O estado de cada opção para o desenho: escolhida antes de verificar;
/// certa e errada depois.
extension on SessaoEstudo {
  EstadoOpcao estadoDe(int opcao) {
    final correcao = this.correcao;
    if (correcao == null) {
      return opcao == escolhida ? EstadoOpcao.escolhida : EstadoOpcao.normal;
    }
    if (opcao == correcao.indiceCerto) return EstadoOpcao.certa;
    if (opcao == correcao.escolhida) return EstadoOpcao.errada;
    return EstadoOpcao.normal;
  }
}
