import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../caminho/controlador_caminho.dart';
import '../caminho/domain/caminho.dart';
import '../progresso/controlador_registo.dart';
import '../progresso/domain/registo_estudo.dart';
import 'data/repositorio_quiz.dart';
import 'domain/caderno.dart';

/// Os 12 cadernos, pela ordem do catálogo, com o Caminho e o uso de cada
/// disciplina. Muda quando o aluno joga.
final cadernosProvider = FutureProvider<List<Caderno>>((ref) async {
  final caminhos = ref.watch(caminhosProvider);
  final usos = usosPorDisciplina(ref.watch(registoProvider));
  final disciplinas = await ref.watch(disciplinasProvider.future);
  return [
    for (final disciplina in disciplinas)
      Caderno(
        disciplina: disciplina,
        caminho: caminhos[disciplina.id] ?? const ProgressoCaminho(),
        usos: usos[disciplina.id] ?? 0,
      ),
  ];
});
