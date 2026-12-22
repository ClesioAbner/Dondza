import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock.dart';
import '../../core/progress/progress_controller.dart';
import 'data/lesson_repository.dart';
import 'domain/lesson.dart';
import 'domain/lesson_session.dart';

/// Regras da lição: escolher, verificar, avançar e acabar.
///
/// Os ecrãs só leem o estado e chamam estes métodos; vidas, XP e sequência
/// passam pelo [ProgressController].
class LessonController extends Notifier<LessonSession?> {
  /// XP de cada resposta certa (B11: «+10 XP»).
  static const xpPerAnswer = 10;

  DateTime get _now => ref.read(clockProvider)();
  ProgressController get _progress => ref.read(progressProvider.notifier);

  @override
  LessonSession? build() => null;

  /// Carrega a próxima lição do tema escolhido e começa-a.
  Future<void> start(LessonContext context) async {
    final category = ref.read(progressProvider).categoryId;
    final lesson = await ref
        .read(lessonRepositoryProvider)
        .nextLesson(category);
    state = LessonSession(lesson: lesson, context: context, startedAt: _now);
  }

  /// Escolhe uma opção (só antes de verificar).
  void select(int option) {
    final session = state;
    if (session == null || session.answered) return;
    state = session.copyWith(selected: () => option);
  }

  /// Tira a escolha (ex.: tocar na palavra já posta no espaço do B15).
  void deselect() {
    final session = state;
    if (session == null || session.answered) return;
    state = session.copyWith(selected: () => null);
  }

  /// Verifica a resposta escolhida. Um erro custa uma vida (exceto a
  /// praticar); uma resposta certa dá XP.
  void check() {
    final session = state;
    final option = session?.selected;
    if (session == null || option == null || session.answered) return;

    if (session.question.isCorrect(option)) {
      final xp = xpPerAnswer * session.context.xpMultiplier;
      _progress.addXp(xp);
      state = session.copyWith(
        phase: AnswerPhase.correct,
        correctCount: session.correctCount + 1,
        xpEarned: session.xpEarned + xp,
        lastXp: xp,
      );
    } else {
      if (!session.context.practice) _progress.loseLife();
      state = session.copyWith(phase: AnswerPhase.wrong);
    }
  }

  /// Avança depois do painel de feedback.
  LessonStep next() {
    final session = state;
    if (session == null) return LessonStep.finished;

    final outOfLives = ref.read(progressProvider).lives.isEmpty;
    if (session.phase == AnswerPhase.wrong && outOfLives) {
      state = null;
      return LessonStep.outOfLives;
    }
    if (session.isLast) {
      _finish(session);
      return LessonStep.finished;
    }
    state = session.copyWith(
      index: session.index + 1,
      selected: () => null,
      phase: AnswerPhase.answering,
    );
    return LessonStep.nextQuestion;
  }

  void _finish(LessonSession session) {
    final lesson = session.context;
    final firstToday = _progress.recordLessonDone();
    if (lesson.practice) _progress.gainLife();
    final unlocked = !lesson.practice && lesson.trailSteps > 0
        ? _progress.advanceTrail(lesson.trailSteps)
        : null;
    state = session.copyWith(
      result: LessonResult(
        xp: session.xpEarned,
        accuracy: (session.correctCount * 100 / session.total).round(),
        duration: _now.difference(session.startedAt),
        streakDays: ref.read(progressProvider).streak.days,
        firstToday: firstToday,
        context: lesson,
        unlocked: unlocked,
      ),
    );
  }

  /// Sai da lição a meio (o «x»).
  void quit() => state = null;
}

final lessonControllerProvider =
    NotifierProvider<LessonController, LessonSession?>(LessonController.new);
