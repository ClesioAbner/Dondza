import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/conta/controlador_conta.dart';
import '../../core/nivel_trilha.dart';
import '../../core/relogio.dart';
import '../caminho/data/repositorio_passos.dart';
import '../caminho/domain/passo.dart';
import '../disciplinas/data/repositorio_quiz.dart';
import '../progresso/controlador_registo.dart';
import '../progresso/domain/registo_estudo.dart';
import 'domain/relatorio.dart';

/// O Relatório de hoje: o registo do dia, a meta do perfil, os nomes das
/// disciplinas e os assuntos dos passos. Muda sozinho quando se responde a
/// mais.
final relatorioDiaProvider = FutureProvider<RelatorioDia>((ref) async {
  final disciplinas = await ref.watch(disciplinasProvider.future);
  final agora = ref.watch(relogioProvider)();
  final hoje = diaDe(agora);
  final dia = ref
      .watch(registoProvider)
      .where((d) => diaDe(d.dia) == hoje)
      .firstOrNull;

  // Os passos de cada disciplina onde respondeu hoje, para o nome do passo.
  final conteudos = <String, ConteudoDisciplina>{};
  for (final chave in (dia?.passos.keys ?? const <String>[])) {
    final id = ChavePasso(chave).disciplina;
    if (conteudos.containsKey(id)) continue;
    try {
      conteudos[id] = await ref.watch(conteudoProvider(id).future);
    } on Object {
      // Sem o nome do passo, o conselho fica de fora.
    }
  }

  return RelatorioDia.de(
    dia,
    hoje: agora,
    meta: ref.watch(contaProvider).perfil?.metaDiaria ?? 10,
    catalogo: {
      for (final d in disciplinas) d.id: (nome: d.nome, imagem: d.imagem),
    },
    assuntoDe: (chave) {
      final nivel = NivelTrilha.values.asNameMap()[chave.nivel];
      if (nivel == null) return null;
      // A chave conta os passos a partir de 0; o caminho, a partir de 1.
      return conteudos[chave.disciplina]
          ?.passo(nivel, chave.passo + 1)
          ?.assunto;
    },
  );
}, retry: (_, _) => null);
