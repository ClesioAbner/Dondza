import 'package:flutter/foundation.dart';

import '../../../core/trail_level.dart';
import 'lesson.dart';
import 'question.dart';

/// Em que ponto está a pergunta atual.
enum AnswerPhase { answering, correct, wrong }

/// O que acontece depois de «Continuar».
enum LessonStep { nextQuestion, finished, outOfLives }

/// Uma lição a decorrer.
@immutable
class LessonSession {
  const LessonSession({
    required this.lesson,
    required this.context,
    required this.startedAt,
    this.index = 0,
    this.selected,
    this.phase = AnswerPhase.answering,
    this.correctCount = 0,
    this.xpEarned = 0,
    this.lastXp = 0,
    this.result,
  });

  final Lesson lesson;
  final LessonContext context;
  final DateTime startedAt;

  /// Índice da pergunta atual.
  final int index;

  /// Opção escolhida (ainda por verificar, ou já verificada).
  final int? selected;
  final AnswerPhase phase;
  final int correctCount;
  final int xpEarned;

  /// XP da última resposta certa (o «+10 XP» do B11).
  final int lastXp;

  /// Preenchido quando a lição acaba (B13).
  final LessonResult? result;

  Question get question => lesson.questions[index];
  int get total => lesson.questions.length;
  bool get isLast => index == total - 1;
  bool get answered => phase != AnswerPhase.answering;

  /// Progresso para a barra do topo (conta a pergunta já respondida).
  double get progress => (index + (answered ? 1 : 0)) / total;

  /// Rótulo por cima da pergunta (ex.: «VERDADEIRO OU FALSO 2 DE 5»).
  String get topicLabel => question.bonus
      ? '${question.topic} BÓNUS'
      : '${question.topic} ${index + 1} DE $total';

  LessonSession copyWith({
    int? index,
    int? Function()? selected,
    AnswerPhase? phase,
    int? correctCount,
    int? xpEarned,
    int? lastXp,
    LessonResult? result,
  }) {
    return LessonSession(
      lesson: lesson,
      context: context,
      startedAt: startedAt,
      index: index ?? this.index,
      selected: selected != null ? selected() : this.selected,
      phase: phase ?? this.phase,
      correctCount: correctCount ?? this.correctCount,
      xpEarned: xpEarned ?? this.xpEarned,
      lastXp: lastXp ?? this.lastXp,
      result: result ?? this.result,
    );
  }
}

/// Resumo de uma lição completa (B13, H42, X01).
@immutable
class LessonResult {
  const LessonResult({
    required this.xp,
    required this.accuracy,
    required this.duration,
    required this.streakDays,
    required this.firstToday,
    required this.context,
    this.unlocked,
  });

  final int xp;

  /// Percentagem de respostas certas (0–100).
  final int accuracy;
  final Duration duration;

  /// Dias de sequência depois desta lição.
  final int streakDays;

  /// Foi a primeira lição do dia (a sequência contou mais um dia).
  final bool firstToday;
  final LessonContext context;

  /// Nível da trilha que esta lição abriu (ex.: o teste final do Médio
  /// abre o Difícil), ou `null`.
  final TrailLevel? unlocked;
}
