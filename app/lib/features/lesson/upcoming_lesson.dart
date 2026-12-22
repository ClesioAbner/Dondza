import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'domain/lesson.dart';

/// A lição que o nó atual da trilha abre: unidade, número e XP.
///
/// Por agora é sempre a primeira lição do nível Iniciante; a trilha
/// substitui isto pelo nó atual.
final upcomingLessonProvider = Provider<LessonContext>(
  (_) => const LessonContext(unitTitle: 'O nosso país', number: 1, count: 6),
);
