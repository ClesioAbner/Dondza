import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../nivel_trilha.dart';
import '../relogio.dart';
import 'posicao_trilha.dart';
import 'progresso_convidado.dart';
import 'repositorio_progresso.dart';

/// Estado do progresso do convidado. Cada mudança é guardada logo.
class ControladorProgresso extends Notifier<ProgressoConvidado> {
  DateTime get _now => ref.read(relogioProvider)();

  @override
  ProgressoConvidado build() {
    final saved = ref.watch(repositorioProgressoProvider).load();
    return saved.copyWith(lives: saved.lives.refreshed(_now));
  }

  /// Aplica [change] ao estado e guarda.
  void _update(ProgressoConvidado Function(ProgressoConvidado) change) {
    state = change(state);
    ref.read(repositorioProgressoProvider).save(state).ignore();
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
  NivelTrilha? advanceTrail(int steps) {
    final before = state.trail;
    final after = before.advance(steps);
    _update((p) => p.copyWith(trail: after));
    return after.level == before.level ? null : after.level;
  }

  /// Salta para um ponto da trilha (página de amostra, para testar).
  void jumpTo(PosicaoTrilha position) =>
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

final progressoProvider =
    NotifierProvider<ControladorProgresso, ProgressoConvidado>(
      ControladorProgresso.new,
    );
