import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/account/controlador_conta.dart';
import '../../core/nivel_trilha.dart';
import '../../core/progress/controlador_progresso.dart';
import 't01_trilha_screen.dart';
import 't02_trilha_convidado_screen.dart';
import 't03_trilha_dificil_screen.dart';
import 't04_trilha_nova_screen.dart';

/// Aba Trilha: mostra o ecrã do nível em que o convidado está
/// (T02 Iniciante sem perfil, T04 Iniciante com perfil, T01 Médio ou
/// T03 Difícil).
class AbaTrilha extends ConsumerWidget {
  const AbaTrilha({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final level = ref.watch(progressoProvider.select((p) => p.trail.level));
    final guest = ref.watch(contaProvider.select((a) => a.isGuest));
    return switch (level) {
      NivelTrilha.iniciante when !guest => const EcraTrilhaNova(),
      NivelTrilha.iniciante => const EcraTrilhaIniciante(),
      NivelTrilha.medio => const EcraTrilhaMedio(),
      NivelTrilha.dificil => const EcraTrilhaDificil(),
    };
  }
}
