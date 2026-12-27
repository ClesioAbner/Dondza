import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/relogio.dart';
import 'data/repositorio_atividade.dart';
import 'domain/atividade.dart';

/// A actividade dos últimos dias. Lições, treinos, rondas e batalhas
/// juntam-se aqui quando acabam.
class ControladorAtividade extends Notifier<List<Atividade>> {
  /// Só a lista de hoje aparece; guardam-se uns dias por causa da meia-noite.
  static const diasGuardados = 7;

  @override
  List<Atividade> build() => ref.watch(repositorioAtividadeProvider).ler();

  Future<void> registar(Atividade atividade) async {
    final hoje = dayOf(ref.read(relogioProvider)());
    final limite = DateTime(hoje.year, hoje.month, hoje.day - diasGuardados);
    state = [
      for (final antiga in state)
        if (antiga.hora.isAfter(limite)) antiga,
      atividade,
    ];
    try {
      await ref.read(repositorioAtividadeProvider).guardar(state);
    } on Object catch (erro) {
      // Não guardar a actividade não pode parar o jogo.
      debugPrint('Actividade por guardar: $erro');
    }
  }
}

final atividadeProvider =
    NotifierProvider<ControladorAtividade, List<Atividade>>(
      ControladorAtividade.new,
    );

/// A lista «Hoje» da aba Jogar, por ordem de hora. Vazia: o JogarVazio.
final atividadeHojeProvider = Provider<List<Atividade>>((ref) {
  final hoje = dayOf(ref.watch(relogioProvider)());
  return [
    for (final atividade in ref.watch(atividadeProvider))
      if (dayOf(atividade.hora) == hoje) atividade,
  ]..sort((a, b) => a.hora.compareTo(b.hora));
});

/// O aviso do JogarOk («Treino guardado · +20 XP»), depois de um treino.
/// A aba Jogar mostra-o ao voltar e apaga-o.
class ControladorAvisoJogar extends Notifier<String?> {
  @override
  String? build() => null;

  void mostrar(String texto) => state = texto;

  void limpar() => state = null;
}

final avisoJogarProvider = NotifierProvider<ControladorAvisoJogar, String?>(
  ControladorAvisoJogar.new,
);
