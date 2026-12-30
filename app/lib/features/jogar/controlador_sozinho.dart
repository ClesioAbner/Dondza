import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/nivel_trilha.dart';
import '../caminho/controlador_caminho.dart';
import '../caminho/data/repositorio_passos.dart';
import '../caminho/domain/caminho.dart';
import '../disciplinas/data/repositorio_quiz.dart';
import '../disciplinas/domain/fonte_ronda.dart';
import 'domain/sozinho.dart';

/// As linhas do Sozinho: «Tudo misturado» primeiro e depois as disciplinas
/// com passos passados, pela ordem das Disciplinas. Vazia se ainda não
/// passou nenhum passo (`11-sozinho-sem-passos`).
final opcoesSozinhoProvider = FutureProvider.autoDispose<List<OpcaoSozinho>>((
  ref,
) async {
  final caminhos = ref.watch(caminhosProvider);
  final comPassos = [
    for (final MapEntry(:key, :value) in caminhos.entries)
      if (value.passados.isNotEmpty) key,
  ];
  if (comPassos.isEmpty) return const [];
  // Todos os pedidos antes do primeiro await.
  final regras = ref.watch(regrasPassosProvider.future);
  final disciplinas = ref.watch(disciplinasProvider.future);
  final conteudos = {
    for (final id in comPassos) id: ref.watch(conteudoProvider(id).future),
  };
  final regrasLidas = await regras;
  final linhas = <OpcaoSozinho>[];
  for (final disciplina in await disciplinas) {
    final conteudo = await conteudos[disciplina.id];
    final progresso = caminhos[disciplina.id];
    if (conteudo == null || progresso == null) continue;
    final passos = <PassoPassado>[];
    var perguntas = 0;
    for (final nivel in NivelTrilha.values) {
      for (var numero = 1; numero <= RegrasCaminho.passosPorNivel; numero++) {
        final passo = conteudo.passo(nivel, numero);
        if (passo == null || !progresso.passou(nivel, numero)) continue;
        passos.add((disciplina: disciplina.id, nivel: nivel, numero: numero));
        perguntas += passo.visiveis(regrasLidas).length;
      }
    }
    if (passos.isEmpty) continue;
    linhas.add(
      OpcaoSozinho(
        id: disciplina.id,
        nome: disciplina.nome,
        imagem: disciplina.capa,
        passos: passos,
        perguntas: perguntas,
      ),
    );
  }
  if (linhas.isEmpty) return const [];
  return [OpcaoSozinho.tudo(linhas), ...linhas];
});
