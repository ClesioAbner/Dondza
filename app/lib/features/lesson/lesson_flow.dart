import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../core/progress/progress_controller.dart';
import 'domain/lesson.dart';
import 'domain/lesson_session.dart';
import 'domain/question.dart';
import 'lesson_controller.dart';
import 'upcoming_lesson.dart';

/// Liga o [LessonController] à navegação: cada passo da lição leva ao
/// ecrã certo (B10, B14, B15, B11, B12, B13, X03).
class LessonFlow {
  const LessonFlow(this.context, this.ref);

  final BuildContext context;
  final WidgetRef ref;

  LessonController get _lesson => ref.read(lessonControllerProvider.notifier);

  /// Rota de cada formato de pergunta.
  static String routeFor(QuestionType type) => switch (type) {
    QuestionType.multipleChoice => AppRoutes.pergunta,
    QuestionType.trueFalse => AppRoutes.verdadeiroFalso,
    QuestionType.fillBlank => AppRoutes.completar,
  };

  /// Começa a próxima lição. Sem vidas, abre o X03.
  Future<void> start({bool practice = false}) async {
    final upcoming = ref.read(upcomingLessonProvider);
    final noLives = ref.read(progressProvider).lives.isEmpty;
    if (!practice && noLives) {
      context.go(AppRoutes.semVidas);
      return;
    }
    await _lesson.start(
      LessonContext(
        unitTitle: upcoming.unitTitle,
        number: upcoming.number,
        count: upcoming.count,
        xpMultiplier: upcoming.xpMultiplier,
        practice: practice,
      ),
    );
    final session = ref.read(lessonControllerProvider);
    if (session != null && context.mounted) {
      context.go(routeFor(session.question.type));
    }
  }

  /// «Verificar»: mostra o B11 ou o B12, com vibração.
  void check() {
    _lesson.check();
    final correct =
        ref.read(lessonControllerProvider)?.phase == AnswerPhase.correct;
    if (correct) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.mediumImpact();
    }
    context.go(correct ? AppRoutes.certo : AppRoutes.errado);
  }

  /// «Continuar» no painel de feedback.
  void next() {
    switch (_lesson.next()) {
      case LessonStep.nextQuestion:
        final session = ref.read(lessonControllerProvider)!;
        context.go(routeFor(session.question.type));
      case LessonStep.finished:
        context.go(AppRoutes.resultado);
      case LessonStep.outOfLives:
        context.go(AppRoutes.semVidas);
    }
  }

  /// O «x» ou o botão de voltar: sai para a trilha.
  void exit() {
    _lesson.quit();
    context.go(AppRoutes.trilha);
  }

  /// Os corações abrem o X03 por cima da lição.
  void openLives() => context.push(AppRoutes.semVidas);
}
