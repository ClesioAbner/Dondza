import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/progress/controlador_progresso.dart';
import 'controlador_desafios.dart';
import 'domain/batalha.dart';
import 'domain/partida.dart';

/// A batalha que se está a jogar (`null` fora de uma batalha).
class ControladorPartida extends Notifier<Partida?> {
  @override
  Partida? build() => null;

  /// Batalha nova contra [opponentId], no tema da pessoa (ou [category]).
  Future<void> start(String opponentId, {String? category}) async {
    final data = await ref.read(desafiosProvider.future);
    state = Partida.start(
      data,
      opponent: data.person(opponentId),
      category: category ?? ref.read(progressoProvider).categoryId,
    );
  }

  /// Continua uma batalha por turnos da lista (K01 «Jogar»).
  Future<void> resume(Batalha battle) async {
    final data = await ref.read(desafiosProvider.future);
    state = Partida.start(
      data,
      opponent: data.person(battle.opponentId),
      category: battle.category,
      battle: battle,
    );
  }

  void answer(int? choice, int seconds) =>
      _change((p) => p.answer(choice, seconds));
  void skip() => _change((p) => p.powerUps.skip > 0 ? p.skip() : p);
  void fiftyFifty() => _change(
    (p) => p.powerUps.fiftyFifty > 0 && p.removed.isEmpty ? p.fiftyFifty() : p,
  );
  void moreTime() => _change((p) => p.powerUps.moreTime > 0 ? p.moreTime() : p);

  /// Guarda o resultado uma só vez (K05): XP e registo de vitórias.
  Future<void> record() async {
    final match = state;
    if (match == null || !match.finished || match.recorded) return;
    state = match.markRecorded();
    ref.read(progressoProvider.notifier).addXp(match.xp);
    // O registo pode ainda estar a carregar.
    await ref.read(desafiosProvider.future);
    ref
        .read(desafiosProvider.notifier)
        .recordResult(
          won: match.won,
          tie: !match.won && !match.lost,
          finished: switch (match.battleId) {
            final id? => match.toBattle(id),
            null => null,
          },
        );
  }

  /// Sai da batalha.
  void quit() => state = null;

  void _change(Partida Function(Partida) change) {
    if (state case final match?) state = change(match);
  }
}

final partidaProvider = NotifierProvider<ControladorPartida, Partida?>(
  ControladorPartida.new,
);
