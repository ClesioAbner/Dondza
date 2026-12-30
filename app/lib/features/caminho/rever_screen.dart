import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import 'widgets/corpo_rever.dart';
import 'widgets/pecas_fim.dart';

/// «Rever as que falhei» da última Marra: as que falhou, uma a uma; no fim
/// volta ao resultado.
class EcraRever extends ConsumerWidget {
  const EcraRever({super.key, required this.disciplina});

  final String disciplina;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fim = fimDe(ref, disciplina);
    if (fim == null || fim.erradas.isEmpty) {
      return SemLicao(disciplina: disciplina);
    }
    return CorpoRever(
      erradas: fim.erradas,
      onVoltar: () => context.voltarOuIr(Rotas.resultadoLicao(disciplina)),
    );
  }
}
