import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/lesson.dart';

/// Fonte das lições. Por agora sem backend.
abstract interface class LessonRepository {
  /// A próxima lição de um tema.
  Future<Lesson> nextLesson(String categoryId);
}

/// Devolve sempre a lição de exemplo `assets/data/licao_demo.json`,
/// com as perguntas tiradas dos ecrãs do design.
class FakeLessonRepository implements LessonRepository {
  const FakeLessonRepository();

  @override
  Future<Lesson> nextLesson(String categoryId) async {
    final raw = await rootBundle.loadString('assets/data/licao_demo.json');
    return Lesson.fromJson(jsonDecode(raw) as Map<String, Object?>);
  }
}

final lessonRepositoryProvider = Provider<LessonRepository>(
  (_) => const FakeLessonRepository(),
);
