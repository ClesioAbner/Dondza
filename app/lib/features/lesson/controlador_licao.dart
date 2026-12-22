import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/progress/controlador_progresso.dart';
import '../../core/relogio.dart';
import 'data/repositorio_licoes.dart';
import 'domain/licao.dart';
import 'domain/sessao_licao.dart';

/// Regras da lição: escolher, verificar, avançar e acabar.
///
/// Os ecrãs só leem o estado e chamam estes métodos; vidas, XP e sequência
/// passam pelo [ControladorProgresso].
class ControladorLicao extends Notifier<SessaoLicao?> {
  /// XP de cada resposta certa (B11: «+10 XP»).
  static const xpPerAnswer = 10;

  DateTime get _now => ref.read(relogioProvider)();
  ControladorProgresso get _progress => ref.read(progressoProvider.notifier);

  @override
  SessaoLicao? build() => null;

  /// Carrega a próxima lição do tema escolhido e começa-a.
  Future<void> start(ContextoLicao context) async {
    final category = ref.read(progressoProvider).categoryId;
    final lesson = await ref
        .read(repositorioLicoesProvider)
        .nextLesson(category, context);
    state = SessaoLicao(lesson: lesson, context: context, startedAt: _now);
  }

  /// Revê erros já respondidos (K05 «Rever»): cada pergunta abre logo no
  /// painel do erro (B12), com a escolha de [choices]. Não custa vidas,
  /// não dá XP e não conta como lição feita.
  void review(Licao lesson, List<int?> choices) {
    if (lesson.questions.isEmpty) return;
    state = SessaoLicao(
      lesson: lesson,
      context: ContextoLicao.review,
      startedAt: _now,
      selected: choices.first,
      phase: FaseResposta.wrong,
      reviewChoices: choices,
    );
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
        phase: FaseResposta.correct,
        correctCount: session.correctCount + 1,
        xpEarned: session.xpEarned + xp,
        lastXp: xp,
      );
    } else {
      if (!session.context.practice) _progress.loseLife();
      state = session.copyWith(phase: FaseResposta.wrong);
    }
  }

  /// Avança depois do painel de feedback.
  PassoLicao next() {
    final session = state;
    if (session == null) return PassoLicao.finished;

    if (session.reviewChoices case final choices?) {
      if (session.isLast) {
        state = null;
        return PassoLicao.reviewed;
      }
      final index = session.index + 1;
      state = session.copyWith(index: index, selected: () => choices[index]);
      return PassoLicao.nextQuestion;
    }

    final outOfLives = ref.read(progressoProvider).lives.isEmpty;
    if (session.phase == FaseResposta.wrong && outOfLives) {
      state = null;
      return PassoLicao.outOfLives;
    }
    if (session.isLast) {
      _finish(session);
      return PassoLicao.finished;
    }
    state = session.copyWith(
      index: session.index + 1,
      selected: () => null,
      phase: FaseResposta.answering,
    );
    return PassoLicao.nextQuestion;
  }

  void _finish(SessaoLicao session) {
    final lesson = session.context;
    final firstToday = _progress.recordLessonDone();
    if (lesson.practice) _progress.gainLife();
    final unlocked = !lesson.practice && lesson.trailSteps > 0
        ? _progress.advanceTrail(lesson.trailSteps)
        : null;
    state = session.copyWith(
      result: ResultadoLicao(
        xp: session.xpEarned,
        accuracy: (session.correctCount * 100 / session.total).round(),
        duration: _now.difference(session.startedAt),
        streakDays: ref.read(progressoProvider).streak.days,
        firstToday: firstToday,
        context: lesson,
        unlocked: unlocked,
      ),
    );
  }

  /// Sai da lição a meio (o «x»).
  void quit() => state = null;
}

final controladorLicaoProvider =
    NotifierProvider<ControladorLicao, SessaoLicao?>(ControladorLicao.new);
