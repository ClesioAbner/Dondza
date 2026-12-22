import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../clock.dart';
import '../trail_level.dart';
import 'guest_progress.dart';
import 'progress_repository.dart';
import 'trail_position.dart';

/// Estado do progresso do convidado. Cada mudança é guardada logo.
class ProgressController extends Notifier<GuestProgress> {
  DateTime get _now => ref.read(clockProvider)();

  @override
  GuestProgress build() {
    final saved = ref.watch(progressRepositoryProvider).load();
    return saved.copyWith(lives: saved.lives.refreshed(_now));
  }

  /// Aplica [change] ao estado e guarda.
  void _update(GuestProgress Function(GuestProgress) change) {
    state = change(state);
    ref.read(progressRepositoryProvider).save(state).ignore();
  }

  /// Junta as vidas que já voltaram (o X03 chama isto a cada segundo).
  void refreshLives() {
    final lives = state.lives.refreshed(_now);
    if (lives.count != state.lives.count) {
      _update((p) => p.copyWith(lives: lives));
    }
  }

  /// Um erro numa lição custa uma vida.
  void loseLife() => _update((p) => p.copyWith(lives: p.lives.lose(_now)));

  /// Praticar no X03 dá uma vida.
  void gainLife() => _update((p) => p.copyWith(lives: p.lives.gain(_now)));

  void addXp(int amount) => _update((p) => p.copyWith(xp: p.xp + amount));

  void selectCategory(String id) => _update((p) => p.copyWith(categoryId: id));

  void markSavePromptSeen() => _update((p) => p.copyWith(savePromptSeen: true));

  /// Avança um passo na trilha (num nível com [steps] passos). Devolve o
  /// nível novo se este passo o abriu.
  TrailLevel? advanceTrail(int steps) {
    final before = state.trail;
    final after = before.advance(steps);
    _update((p) => p.copyWith(trail: after));
    return after.level == before.level ? null : after.level;
  }

  /// Salta para um ponto da trilha (página de amostra, para testar).
  void jumpTo(TrailPosition position) =>
      _update((p) => p.copyWith(trail: position));

  /// Regista uma lição completa. Devolve `true` se foi a primeira de hoje
  /// (a sequência contou mais um dia).
  bool recordLessonDone() {
    final before = state.streak;
    final after = before.recordPlay(_now);
    _update((p) => p.copyWith(streak: after, firstLessonDone: true));
    // `recordPlay` devolve o mesmo objeto se já tinha jogado hoje.
    return !identical(after, before);
  }
}

final progressProvider = NotifierProvider<ProgressController, GuestProgress>(
  ProgressController.new,
);
