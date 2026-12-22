import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/progress/progress_controller.dart';
import '../../core/trail_level.dart';
import 't01_trilha_screen.dart';
import 't02_trilha_convidado_screen.dart';
import 't03_trilha_dificil_screen.dart';

/// Aba Trilha: mostra o ecrã do nível em que o convidado está
/// (T02 Iniciante, T01 Médio ou T03 Difícil).
class TrilhaTab extends ConsumerWidget {
  const TrilhaTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final level = ref.watch(progressProvider.select((p) => p.trail.level));
    return switch (level) {
      TrailLevel.iniciante => const TrilhaInicianteScreen(),
      TrailLevel.medio => const TrilhaMedioScreen(),
      TrailLevel.dificil => const TrilhaDificilScreen(),
    };
  }
}
