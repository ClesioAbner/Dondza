import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/rotas.dart';
import '../../../core/dondo.dart';
import '../../../core/movimento.dart';
import '../../../core/progress/controlador_progresso.dart';
import '../../../core/widgets/componentes.dart';
import '../controlador_licao.dart';
import '../domain/pergunta.dart';
import '../domain/sessao_licao.dart';
import '../fluxo_licao.dart';
import 'corpo_completar.dart';
import 'corpo_escolha_multipla.dart';
import 'corpo_verdadeiro_falso.dart';
import 'estrutura_licao.dart';

/// A pergunta atual da lição, em qualquer formato e fase.
///
/// Antes de verificar mostra «Verificar» (B10, B14, B15); depois mostra o
/// painel de feedback (B11 certo, B12 errado) e o Dondo reage.
class VistaPergunta extends ConsumerWidget {
  const VistaPergunta({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(controladorLicaoProvider);
    if (session == null) return const _SemLicao();

    final lives = ref.watch(progressoProvider.select((p) => p.lives.count));
    final controller = ref.read(controladorLicaoProvider.notifier);
    final flow = FluxoLicao(context, ref);
    final question = session.question;

    return EstruturaLicao(
      progress: session.progress,
      lives: lives,
      animateLifeLoss:
          session.phase == FaseResposta.wrong && !session.context.practice,
      topic: session.topicLabel,
      prompt: question.prompt,
      mascot: _DondoReage(phase: session.phase, idle: question.mascot),
      onClose: flow.exit,
      onHeartsTap: flow.openLives,
      body: switch (question.type) {
        TipoPergunta.multipleChoice => CorpoEscolhaMultipla(
          session: session,
          onSelect: controller.select,
        ),
        TipoPergunta.trueFalse => CorpoVerdadeiroFalso(
          session: session,
          onSelect: controller.select,
        ),
        TipoPergunta.fillBlank => CorpoCompletar(
          session: session,
          onSelect: controller.select,
          onClear: controller.deselect,
        ),
      },
      action: session.answered
          ? null
          : Botao(
              label: 'Verificar',
              onPressed: session.selected == null ? null : flow.check,
            ),
      feedback: session.answered ? _feedback(session, flow) : null,
    );
  }

  /// Painel do B11 / B12 com o texto certo para a opção escolhida.
  Widget _feedback(SessaoLicao session, FluxoLicao flow) {
    final correct = session.phase == FaseResposta.correct;
    final question = session.question;
    return PainelResposta(
      correct: correct,
      title: correct
          ? 'Muito bem!'
          : 'Quase. A certa é ${question.correctOption}.',
      xpEarned: correct ? session.lastXp : null,
      explanation: question.explanationFor(session.selected),
      onContinue: flow.next,
    );
  }
}

/// O Dondo da pergunta: pensa enquanto se responde, salta no certo (boa)
/// e inclina-se no erro (ups).
class _DondoReage extends StatelessWidget {
  const _DondoReage({required this.phase, required this.idle});

  final FaseResposta phase;
  final PoseDondo idle;

  @override
  Widget build(BuildContext context) {
    return switch (phase) {
      FaseResposta.answering => idle.inQuestion,
      FaseResposta.correct =>
        PoseDondo.boa.inQuestion.dzAnimate(context).dzJump(),
      FaseResposta.wrong =>
        PoseDondo.ups.inQuestion.dzAnimate(context).dzTilt(),
    };
  }
}

/// Sem lição a decorrer (ex.: a app foi reaberta neste ecrã): volta à trilha.
///
/// Se este ecrã já está a sair (a lição acabou e outro ecrã abriu por
/// cima, ex.: X03 ou K01), não faz nada.
class _SemLicao extends StatelessWidget {
  const _SemLicao();

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      if (ModalRoute.of(context)?.isCurrent ?? true) context.go(Rotas.trilha);
    });
    return const Scaffold();
  }
}
