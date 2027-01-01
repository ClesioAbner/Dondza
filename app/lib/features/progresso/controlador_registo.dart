import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

  /// O tempo de uma pergunta quando não se sabe (a primeira de cada vez).
  static const segundosPorOmissao = 35;

  /// Mais do que isto entre duas respostas é uma pausa, não a pergunta.
  static const pausa = Duration(minutes: 3);

  DateTime? _ultima;

  /// Conta uma resposta de hoje; com [disciplina], também no Relatório, e
  /// com [passo] ([ChavePasso]) no «Para amanhã». O tempo é o que passou
  /// desde a resposta anterior (sem as pausas).
  Future<void> registar({
    required bool certa,
    String? disciplina,
    String? passo,
  }) async {
    final agora = ref.read(relogioProvider)();
    final hoje = diaDe(agora);
    final desde = _ultima == null ? null : agora.difference(_ultima!);
    _ultima = agora;
    final segundos = desde == null || desde > pausa || desde.isNegative
        ? segundosPorOmissao
        : desde.inSeconds;
    final limite = DateTime(hoje.year, hoje.month, hoje.day - diasGuardados);
    final outros = [
      for (final dia in state)
        if (diaDe(dia.dia) != hoje && dia.dia.isAfter(limite)) dia,
    ];
    final deHoje = state.where((d) => diaDe(d.dia) == hoje).firstOrNull;
    state = [
      ...outros,
      (deHoje ?? DiaEstudo(dia: hoje, respostas: 0, certas: 0)).mais(
        certa: certa,
        disciplina: disciplina,
        passo: passo,
        hora: agora.hour,
        segundos: segundos,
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
