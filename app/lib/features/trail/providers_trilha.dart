import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/progress/controlador_progresso.dart';
import '../lesson/domain/licao.dart';
import 'data/repositorio_trilha.dart';

/// A lição que o nó atual da trilha abre: unidade, número e XP.
final proximaLicaoProvider = FutureProvider<ContextoLicao>((ref) async {
  final units = await ref.watch(unidadesTrilhaProvider.future);
  final position = ref.watch(progressoProvider.select((p) => p.trail));
  return units[position.level]!.lessonAt(position.step);
});
