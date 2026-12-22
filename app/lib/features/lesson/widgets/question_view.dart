import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/dondo.dart';
import '../../../core/motion.dart';
import '../../../core/progress/progress_controller.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/lesson_session.dart';
import '../domain/question.dart';
import '../lesson_controller.dart';
import '../lesson_flow.dart';
import 'fill_blank_body.dart';
import 'lesson_layout.dart';
import 'multiple_choice_body.dart';
import 'true_false_body.dart';

/// A pergunta atual da lição, em qualquer formato e fase.
///
/// Antes de verificar mostra «Verificar» (B10, B14, B15); depois mostra o
/// painel de feedback (B11 certo, B12 errado) e o Dondo reage.
class QuestionView extends ConsumerWidget {
  const QuestionView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(lessonControllerProvider);
    if (session == null) return const _NoLesson();

    final lives = ref.watch(progressProvider.select((p) => p.lives.count));
    final controller = ref.read(lessonControllerProvider.notifier);
    final flow = LessonFlow(context, ref);
    final question = session.question;

    return LessonLayout(
      progress: session.progress,
      lives: lives,
      animateLifeLoss:
          session.phase == AnswerPhase.wrong && !session.context.practice,
      topic: session.topicLabel,
      prompt: question.prompt,
      mascot: _ReactingDondo(phase: session.phase, idle: question.mascot),
      onClose: flow.exit,
      onHeartsTap: flow.openLives,
      body: switch (question.type) {
        QuestionType.multipleChoice => MultipleChoiceBody(
          session: session,
          onSelect: controller.select,
        ),
        QuestionType.trueFalse => TrueFalseBody(
          session: session,
          onSelect: controller.select,
        ),
        QuestionType.fillBlank => FillBlankBody(
          session: session,
          onSelect: controller.select,
          onClear: controller.deselect,
        ),
      },
      action: session.answered
          ? null
          : DzButton(
              label: 'Verificar',
              onPressed: session.selected == null ? null : flow.check,
            ),
      feedback: session.answered ? _feedback(session, flow) : null,
    );
  }

  /// Painel do B11 / B12 com o texto certo para a opção escolhida.
  Widget _feedback(LessonSession session, LessonFlow flow) {
    final correct = session.phase == AnswerPhase.correct;
    final question = session.question;
    return FeedbackSheet(
      correct: correct,
      title: correct
          ? 'Muito bem!'
          : 'Quase. A certa é ${question.correctOption}.',
      xpEarned: correct ? session.lastXp : null,
      explanation: question.explanationFor(session.selected!),
      onContinue: flow.next,
    );
  }
}

/// O Dondo da pergunta: pensa enquanto se responde, salta no certo (boa)
/// e inclina-se no erro (ups).
class _ReactingDondo extends StatelessWidget {
  const _ReactingDondo({required this.phase, required this.idle});

  final AnswerPhase phase;
  final DondoPose idle;

  @override
  Widget build(BuildContext context) {
    return switch (phase) {
      AnswerPhase.answering => idle.inQuestion,
      AnswerPhase.correct =>
        DondoPose.boa.inQuestion.dzAnimate(context).dzJump(),
      AnswerPhase.wrong => DondoPose.ups.inQuestion.dzAnimate(context).dzTilt(),
    };
  }
}

/// Sem lição a decorrer (ex.: a app foi reaberta neste ecrã): volta à trilha.
class _NoLesson extends StatelessWidget {
  const _NoLesson();

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) context.go(AppRoutes.trilha);
    });
    return const Scaffold();
  }
}
