import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/nivel_trilha.dart';
import '../../core/progress/controlador_progresso.dart';
import 't01_trilha_screen.dart';
import 't03_trilha_dificil_screen.dart';
import 't04_trilha_nova_screen.dart';

/// Aba Trilha: mostra o ecrã do nível em que a pessoa está (T04
/// Iniciante, T01 Médio ou T03 Difícil).
class AbaTrilha extends ConsumerWidget {
  const AbaTrilha({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final level = ref.watch(progressoProvider.select((p) => p.trail.level));
    return switch (level) {
      NivelTrilha.iniciante => const EcraTrilhaNova(),
      NivelTrilha.medio => const EcraTrilhaMedio(),
      NivelTrilha.dificil => const EcraTrilhaDificil(),
    };
  }
}
