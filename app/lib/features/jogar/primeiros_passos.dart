import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/nivel_trilha.dart';
import '../caminho/data/repositorio_passos.dart';
import '../disciplinas/controlador_cadernos.dart';

/// O passo 1 de uma disciplina, para quem ainda não passou nenhum passo
/// (Sozinho sem passos): «A ordem das contas, Matemática, passo 1».
typedef PrimeiroPasso = ({
  String disciplina,
  String nomeDisciplina,
  String imagem,
  String assunto,
});

/// Os passos 1 das três disciplinas mais usadas (pela ordem do catálogo, se
/// empatarem).
final primeirosPassosProvider = FutureProvider.autoDispose<List<PrimeiroPasso>>(
  (ref) async {
    const quantos = 3;
    final cadernos = [...await ref.watch(cadernosProvider.future)];
    // O sort do Dart é estável: com os mesmos usos, fica a ordem do catálogo.
    cadernos.sort((a, b) => b.usos.compareTo(a.usos));
    final passos = <PrimeiroPasso>[];
    for (final caderno in cadernos.take(quantos)) {
      final disciplina = caderno.disciplina;
      String? assunto;
      try {
        final conteudo = await ref.watch(
          conteudoProvider(disciplina.id).future,
        );
        assunto = conteudo.passo(NivelTrilha.values.first, 1)?.assunto;
      } on Object {
        assunto = null;
      }
      passos.add((
        disciplina: disciplina.id,
        nomeDisciplina: disciplina.nome,
        imagem: disciplina.imagem,
        assunto: assunto ?? 'Passo 1',
      ));
    }
    return passos;
  },
  retry: (_, _) => null,
);
