import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import 'servico_lembretes.dart';

/// Depois do primeiro passo passado, segue para [depois] passando, uma só
/// vez, por «A que horas te lembro de marrar?»
/// (`1-depois-do-primeiro-passo`), com o passo que passou.
void seguirComLembrete(
  BuildContext context,
  WidgetRef ref, {
  required String depois,
  required String disciplina,
  required int passo,
}) {
  if (ref.read(repositorioLembretesProvider).perguntado) {
    context.go(depois);
    return;
  }
  context.go(
    Rotas.primeiroLembrete(
      depois: depois,
      disciplina: disciplina,
      passo: passo,
    ),
  );
}
