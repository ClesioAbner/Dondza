import 'package:flutter/foundation.dart';

import '../../../core/trail_level.dart';
import 'question.dart';

/// Uma lição: uma lista curta de perguntas.
@immutable
class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.questions,
  });

  factory Lesson.fromJson(Map<String, Object?> json) => Lesson(
    id: json['id']! as String,
    title: json['title']! as String,
    questions: [
      for (final q in json['questions']! as List<Object?>)
        Question.fromJson(q! as Map<String, Object?>),
    ],
  );

  final String id;
  final String title;
  final List<Question> questions;
}

/// De onde vem a lição e o que vale (dado pela trilha ou pelo X03).
@immutable
class LessonContext {
  const LessonContext({
    required this.unitTitle,
    required this.number,
    required this.count,
    this.xpMultiplier = 1,
    this.practice = false,
    this.trailSteps = 0,
    this.finalTest = false,
    this.level,
  });

  /// Nome da unidade (ex.: «Moçambique de norte a sul»).
  final String unitTitle;

  /// Lição [number] de [count] na unidade.
  final int number;
  final int count;

  /// 2 no nível Difícil.
  final int xpMultiplier;

  /// Prática do X03: os erros não custam vidas e no fim ganha-se 1 vida.
  final bool practice;

  /// Passos do nível da trilha de onde veio; ao acabar, a trilha avança
  /// um passo. 0 = não avança.
  final int trailSteps;

  /// É o teste final do nível (o troféu).
  final bool finalTest;

  /// Nível da trilha de onde veio.
  final TrailLevel? level;

  /// A mesma lição, mas como prática do X03 (não avança a trilha).
  LessonContext asPractice() => LessonContext(
    unitTitle: unitTitle,
    number: number,
    count: count,
    xpMultiplier: xpMultiplier,
    practice: true,
    level: level,
  );
}
