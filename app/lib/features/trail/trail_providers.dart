import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/progress/progress_controller.dart';
import '../lesson/domain/lesson.dart';
import 'data/trail_repository.dart';

/// A lição que o nó atual da trilha abre: unidade, número e XP.
final upcomingLessonProvider = FutureProvider<LessonContext>((ref) async {
  final units = await ref.watch(trailUnitsProvider.future);
  final position = ref.watch(progressProvider.select((p) => p.trail));
  return units[position.level]!.lessonAt(position.step);
});
