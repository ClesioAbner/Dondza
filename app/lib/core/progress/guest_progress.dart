import 'package:flutter/foundation.dart';

import 'lives.dart';
import 'streak.dart';
import 'trail_position.dart';

/// Progresso de quem joga sem conta, guardado só no telemóvel.
@immutable
class GuestProgress {
  const GuestProgress({
    this.lives = const Lives(),
    this.xp = 0,
    this.streak = const Streak(),
    this.categoryId = 'cultura',
    this.firstLessonDone = false,
    this.savePromptSeen = false,
    this.trail = const TrailPosition(),
  });

  factory GuestProgress.fromJson(Map<String, Object?> json) => GuestProgress(
    lives: Lives.fromJson(json['lives']! as Map<String, Object?>),
    xp: json['xp']! as int,
    streak: Streak.fromJson(json['streak']! as Map<String, Object?>),
    categoryId: json['categoryId']! as String,
    firstLessonDone: json['firstLessonDone']! as bool,
    savePromptSeen: json['savePromptSeen']! as bool,
    // Guardado antes da trilha existir: começa no início.
    trail: switch (json['trail']) {
      final Map<String, Object?> trail => TrailPosition.fromJson(trail),
      _ => const TrailPosition(),
    },
  );

  final Lives lives;
  final int xp;
  final Streak streak;

  /// Tema escolhido no J02.
  final String categoryId;

  /// Já completou a primeira lição (o splash passa a abrir a trilha).
  final bool firstLessonDone;

  /// Já viu o convite para criar perfil (H42).
  final bool savePromptSeen;

  /// Nível e passo atuais da trilha.
  final TrailPosition trail;

  GuestProgress copyWith({
    Lives? lives,
    int? xp,
    Streak? streak,
    String? categoryId,
    bool? firstLessonDone,
    bool? savePromptSeen,
    TrailPosition? trail,
  }) {
    return GuestProgress(
      lives: lives ?? this.lives,
      xp: xp ?? this.xp,
      streak: streak ?? this.streak,
      categoryId: categoryId ?? this.categoryId,
      firstLessonDone: firstLessonDone ?? this.firstLessonDone,
      savePromptSeen: savePromptSeen ?? this.savePromptSeen,
      trail: trail ?? this.trail,
    );
  }

  Map<String, Object?> toJson() => {
    'lives': lives.toJson(),
    'xp': xp,
    'streak': streak.toJson(),
    'categoryId': categoryId,
    'firstLessonDone': firstLessonDone,
    'savePromptSeen': savePromptSeen,
    'trail': trail.toJson(),
  };
}
