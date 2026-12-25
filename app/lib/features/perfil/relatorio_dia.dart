import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/account/controlador_conta.dart';
import '../../core/relogio.dart';
import '../disciplinas/data/repositorio_quiz.dart';
import '../progresso/controlador_registo.dart';
import 'domain/relatorio.dart';

/// O Relatório de hoje: o registo do dia, a meta do perfil e os nomes das
/// disciplinas do catálogo. Muda sozinho quando se responde a mais.
final relatorioDiaProvider = FutureProvider<RelatorioDia>((ref) async {
  final disciplinas = await ref.watch(disciplinasProvider.future);
  final hoje = dayOf(ref.watch(relogioProvider)());
  final dia = ref
      .watch(registoProvider)
      .where((d) => dayOf(d.dia) == hoje)
      .firstOrNull;
  return RelatorioDia.de(
    dia,
    meta: ref.watch(contaProvider).profile?.dailyQuestions ?? 10,
    catalogo: {
      for (final d in disciplinas) d.id: (nome: d.nome, imagem: d.imagem),
    },
  );
}, retry: (_, _) => null);
