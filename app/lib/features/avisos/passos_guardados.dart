import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../caminho/controlador_caminho.dart';
import '../caminho/data/repositorio_passos.dart';
import '../disciplinas/data/repositorio_quiz.dart';
import '../progresso/controlador_registo.dart';

/// Um passo que se pode marrar sem internet: «Ao quadrado, Matemática,
/// passo 3».
typedef PassoGuardado = ({
  String disciplina,
  String nomeDisciplina,
  String imagem,
  String assunto,
  int numero,
});

/// Os passos guardados no telemóvel (Sem internet): o passo em curso de
/// cada disciplina já começada, a última usada primeiro. Até três.
final passosGuardadosProvider = FutureProvider.autoDispose<List<PassoGuardado>>(
  (ref) async {
    const maximo = 3;
    final disciplinas = await ref.watch(disciplinasProvider.future);
    // As disciplinas por ordem de uso: as mais recentes primeiro.
    final usadas = <String>[
      for (final dia in ref.watch(registoProvider).reversed)
        ...dia.disciplinas.keys,
    ];
    final ordem = {for (final (i, id) in usadas.indexed) id: i};
    final comecadas =
        [
          for (final d in disciplinas)
            if (ref.watch(caminhoProvider(d.id)) case final progresso
                when progresso.comecado || ordem.containsKey(d.id))
              if (!progresso.terminado) (d, progresso),
        ]..sort(
          (a, b) =>
              (ordem[a.$1.id] ?? 1 << 20).compareTo(ordem[b.$1.id] ?? 1 << 20),
        );

    final passos = <PassoGuardado>[];
    for (final (disciplina, progresso) in comecadas.take(maximo)) {
      final numero = progresso.passo + 1;
      String? assunto;
      try {
        final conteudo = await ref.watch(
          conteudoProvider(disciplina.id).future,
        );
        assunto = conteudo.passo(progresso.nivel, numero)?.assunto;
      } on Object {
        assunto = null;
      }
      passos.add((
        disciplina: disciplina.id,
        nomeDisciplina: disciplina.nome,
        imagem: disciplina.imagem,
        assunto: assunto ?? 'Passo $numero',
        numero: numero,
      ));
    }
    return passos;
  },
  retry: (_, _) => null,
);
