import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../caminho/widgets/corpo_rever.dart';
import '../estudo/widgets/redirecionar.dart';
import 'controlador_duelo.dart';

/// «Rever as que falhei» depois de perder uma batalha: as que falhou, uma
/// a uma, com a certa; no fim volta ao resultado.
class EcraReverBatalha extends ConsumerWidget {
  const EcraReverBatalha({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final partida = ref.watch(controladorDueloProvider);
    if (partida == null || partida.erradas.isEmpty) {
      return const Redirecionar(Rotas.jogar);
    }
    return CorpoRever(
      erradas: partida.erradas,
      onVoltar: () => context.voltarOuIr(Rotas.fimDuelo),
    );
  }
}
