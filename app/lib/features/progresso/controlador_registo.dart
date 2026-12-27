import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/account/controlador_conta.dart';
import '../../core/relogio.dart';
import 'data/repositorio_registo.dart';
import 'domain/registo_estudo.dart';

/// As respostas de cada dia. Cada pergunta corrigida (lições, disciplinas,
/// Geografia) conta aqui.
class ControladorRegisto extends Notifier<List<DiaEstudo>> {
  /// Os dias mais antigos saem: o Progresso só mostra 30.
  static const diasGuardados = 60;

  @override
  List<DiaEstudo> build() => ref.watch(repositorioRegistoProvider).ler();

  /// Conta uma resposta de hoje; com [disciplina], também no Relatório.
  Future<void> registar({required bool certa, String? disciplina}) async {
    final hoje = dayOf(ref.read(relogioProvider)());
    final limite = DateTime(hoje.year, hoje.month, hoje.day - diasGuardados);
    final outros = [
      for (final dia in state)
        if (dayOf(dia.dia) != hoje && dia.dia.isAfter(limite)) dia,
    ];
    final deHoje = state.where((d) => dayOf(d.dia) == hoje).firstOrNull;
    state = [
      ...outros,
      (deHoje ?? DiaEstudo(dia: hoje, respostas: 0, certas: 0)).mais(
        certa: certa,
        disciplina: disciplina,
      ),
    ];
    try {
      await ref.read(repositorioRegistoProvider).guardar(state);
    } on Object catch (erro) {
      // Não guardar o registo não pode parar o jogo.
      debugPrint('Registo por guardar: $erro');
    }
  }
}

final registoProvider = NotifierProvider<ControladorRegisto, List<DiaEstudo>>(
  ControladorRegisto.new,
);

/// As contas de um período (Prog7, Prog30); `null` se ainda não respondeu
/// a nada (ProgVazio).
final resumoProgressoProvider = Provider.family<ResumoProgresso?, Periodo>((
  ref,
  periodo,
) {
  final dias = ref.watch(registoProvider);
  if (dias.isEmpty) return null;
  return ResumoProgresso.de(
    dias,
    periodo: periodo,
    hoje: ref.watch(relogioProvider)(),
    meta: ref.watch(contaProvider).profile?.dailyQuestions ?? 10,
  );
});

/// Os dias seguidos a jogar (a chama da aba Jogar).
final diasSeguidosProvider = Provider<int>(
  (ref) => diasSeguidos(
    ref.watch(registoProvider),
    hoje: ref.watch(relogioProvider)(),
  ),
);
