import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../design/design.dart';
import 'controlador_ronda.dart';
import 'domain/fonte_ronda.dart';
import 'domain/pergunta_quiz.dart';
import 'domain/ronda.dart';
import 'widgets/fim_ronda.dart';
import 'widgets/grelha_bandeiras.dart';
import 'widgets/imagem_pergunta.dart';
import 'widgets/linha_correcao.dart';

/// O jogo de uma disciplina (Q_xxx) ou de Geografia (GeoBandeira,
/// GeoEscolhe, GeoMapa, GeoCultura): escolher → Verificar → certa ou
/// errada → Continuar. No fim, a pontuação e a revisão das erradas.
class EcraQuiz extends ConsumerWidget {
  const EcraQuiz({super.key, required this.fonte, required this.voltarPara});

  final FonteRonda fonte;

  /// Para onde vão o × e «Voltar» (o menu da disciplina).
  final String voltarPara;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ronda = ref.watch(controladorRondaProvider(fonte));
    void sair() => context.popOrGo(voltarPara);
    return switch (ronda) {
      AsyncData(:final value) when value.terminada => FimRonda(
        ronda: value,
        onVoltar: sair,
        onJogarOutraVez: () =>
            ref.read(controladorRondaProvider(fonte).notifier).jogarOutraVez(),
      ),
      AsyncData(:final value) => Scaffold(
        backgroundColor: CorExtra.branco,
        body: SafeArea(
          child: _Pergunta(fonte: fonte, ronda: value, onSair: sair),
        ),
      ),
      AsyncError() => Scaffold(
        backgroundColor: CorExtra.branco,
        body: SafeArea(
          child: ErroCarregar(
            onTentar: () => ref.invalidate(controladorRondaProvider(fonte)),
          ),
        ),
      ),
      _ => const Scaffold(
        backgroundColor: CorExtra.branco,
        body: SafeArea(child: ACarregar()),
      ),
    };
  }
}

class _Pergunta extends ConsumerWidget {
  const _Pergunta({
    required this.fonte,
    required this.ronda,
    required this.onSair,
  });

  final FonteRonda fonte;
  final Ronda ronda;
  final VoidCallback onSair;

  /// O × tem `margin-left: -12px`.
  static const _recuoSair = 12.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controlador = ref.read(controladorRondaProvider(fonte).notifier);
    final pergunta = ronda.atual;
    final nivel = pergunta.nivel;
    final escolher = ronda.verificada ? null : controlador.escolher;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: Margem.ecra - _recuoSair,
              right: Margem.ecra,
            ),
            child: TopoJogo(
              progresso: ronda.progresso,
              numero: ronda.indice + 1,
              total: ronda.total,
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
                  const SizedBox(height: 10),
                  if (nivel != null)
                    Text(
                      nivel.label.toUpperCase(),
                      style: Letra.rotulo.copyWith(letterSpacing: 0.72),
                    ),
                  const SizedBox(height: 6),
                  Semantics(
                    header: true,
                    child: Text(pergunta.enunciado, style: _estiloPergunta),
                  ).entrar(context),
                  if (pergunta.imagem case final imagem?) ...[
                    const SizedBox(height: 14),
                    ImagemPergunta(imagem),
                  ],
                  if (pergunta.forma == FormaPergunta.escolherImagem) ...[
                    const SizedBox(height: 20),
                    GrelhaBandeiras(
                      pergunta: pergunta,
                      estadoDe: ronda.estadoDe,
                      onEscolher: escolher,
                    ),
                  ] else ...[
                    const SizedBox(height: 16),
                    for (final (i, opcao) in pergunta.opcoes.indexed) ...[
                      if (i > 0) const SizedBox(height: 10),
                      OpcaoResposta.compacta(
                        texto: opcao,
                        estado: ronda.estadoDe(i),
                        onTap: escolher == null ? null : () => escolher(i),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Margem.ecra),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LinhaCorrecao(ronda: ronda),
                if (ronda.verificada)
                  Botao('Continuar', relevo: true, onTap: controlador.seguinte)
                else
                  Botao(
                    'Verificar',
                    relevo: true,
                    onTap: ronda.escolhida == null
                        ? null
                        : () => _verificar(context, controlador),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// A correcção pode falhar (sem rede): avisa, e «Verificar» continua
  /// activo para tentar outra vez.
  static Future<void> _verificar(
    BuildContext context,
    ControladorRonda controlador,
  ) async {
    try {
      await controlador.verificar();
    } on Object {
      if (context.mounted) {
        avisarFalha(context, 'Sem ligação. Tenta outra vez.');
      }
    }
  }

  /// `font-size: 23px; line-height: 1.25; font-weight: 800;
  /// letter-spacing: -.02em`.
  static final _estiloPergunta = Letra.pergunta.copyWith(
    fontSize: 23,
    height: 1.25,
    letterSpacing: -0.46,
  );
}

/// O estado de cada opção para o desenho: escolhida antes de verificar;
/// certa e errada depois.
extension EstadoNaRonda on Ronda {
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
