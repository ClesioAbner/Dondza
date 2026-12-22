import 'package:flutter/foundation.dart';

import '../../../core/trail_level.dart';
import '../../lesson/domain/lesson.dart';

/// A unidade que se joga num nível da trilha (ex.: Médio, unidade 3,
/// «Moçambique de norte a sul»): [lessons] lições e, no Médio e no
/// Difícil, um teste final (o troféu).
@immutable
class TrailUnit {
  const TrailUnit({
    required this.level,
    required this.number,
    required this.title,
    required this.lessons,
    required this.finalTest,
  });

  factory TrailUnit.fromJson(Map<String, Object?> json) => TrailUnit(
    level: TrailLevel.values.byName(json['level']! as String),
    number: json['unit']! as int,
    title: json['title']! as String,
    lessons: json['lessons']! as int,
    finalTest: json['finalTest']! as bool,
  );

  final TrailLevel level;

  /// Número da unidade (ex.: «UNIDADE 3»).
  final int number;
  final String title;
  final int lessons;

  /// Tem troféu no fim (teste final do nível).
  final bool finalTest;

  /// Passos do nível: as lições e o troféu, se houver.
  int get steps => lessons + (finalTest ? 1 : 0);

  /// O passo [step] é o teste final?
  bool isFinalTest(int step) => finalTest && step == lessons;

  /// A lição que o passo [step] abre.
  LessonContext lessonAt(int step) => LessonContext(
    unitTitle: title,
    number: step + 1,
    count: lessons,
    xpMultiplier: level.xpMultiplier,
    trailSteps: steps,
    finalTest: isFinalTest(step),
    level: level,
  );
}
