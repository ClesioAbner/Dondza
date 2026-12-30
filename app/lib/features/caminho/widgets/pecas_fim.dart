import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/rotas.dart';
import '../../../design/design.dart';
import '../controlador_caminho.dart';
import '../domain/caminho.dart';

/// A última lição acabada, se é da [disciplina]; `null` se não há (a app
/// reabriu no resultado).
FimLicao? fimDe(WidgetRef ref, String disciplina) {
  final fim = ref.watch(fimLicaoProvider);
  return fim != null && fim.disciplina == disciplina ? fim : null;
}

/// Sem lição acabada: volta ao Caminho da disciplina.
class SemLicao extends StatelessWidget {
  const SemLicao({super.key, required this.disciplina});

  final String disciplina;

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) context.go(Rotas.caminho(disciplina));
    });
    return Scaffold(backgroundColor: context.cores.fundo);
  }
}
