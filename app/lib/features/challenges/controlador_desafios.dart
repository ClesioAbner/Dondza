import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/repositorio_desafios.dart';
import 'domain/batalha.dart';
import 'domain/desafios.dart';

/// Os dados da aba Desafios e o registo de vitórias, que muda no fim de
/// cada batalha.
class ControladorDesafios extends AsyncNotifier<Desafios> {
  @override
  Future<Desafios> build() => ref.watch(repositorioDesafiosProvider).load();

  /// Regista o fim de uma batalha: vitória, derrota ou empate (que não
  /// conta para nenhum lado) e, se era uma batalha por turnos da lista,
  /// deixa-a como terminada.
  void recordResult({required bool won, bool tie = false, Batalha? finished}) {
    final data = state.value;
    if (data == null) return;
    final lost = !won && !tie;
    state = AsyncData(
      data.copyWith(
        wins: won ? data.wins + 1 : data.wins,
        losses: lost ? data.losses + 1 : data.losses,
        streak: won ? data.streak + 1 : (lost ? 0 : data.streak),
        battles: [
          for (final b in data.battles)
            if (finished != null && b.id == finished.id) finished else b,
        ],
      ),
    );
  }
}

final desafiosProvider = AsyncNotifierProvider<ControladorDesafios, Desafios>(
  ControladorDesafios.new,
);
