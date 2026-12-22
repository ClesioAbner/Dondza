import 'package:flutter/foundation.dart';

import 'posicao_trilha.dart';
import 'sequencia.dart';
import 'vidas.dart';

/// Progresso de quem joga sem conta, guardado só no telemóvel.
@immutable
class ProgressoConvidado {
  const ProgressoConvidado({
    this.lives = const Vidas(),
    this.xp = 0,
    this.streak = const Sequencia(),
    this.categoryId = 'cultura',
    this.firstLessonDone = false,
    this.savePromptSeen = false,
    this.trail = const PosicaoTrilha(),
  });

  factory ProgressoConvidado.fromJson(Map<String, Object?> json) =>
      ProgressoConvidado(
        lives: Vidas.fromJson(json['lives']! as Map<String, Object?>),
        xp: json['xp']! as int,
        streak: Sequencia.fromJson(json['streak']! as Map<String, Object?>),
        categoryId: json['categoryId']! as String,
        firstLessonDone: json['firstLessonDone']! as bool,
        savePromptSeen: json['savePromptSeen']! as bool,
        // Guardado antes da trilha existir: começa no início.
        trail: switch (json['trail']) {
          final Map<String, Object?> trail => PosicaoTrilha.fromJson(trail),
          _ => const PosicaoTrilha(),
        },
      );

  final Vidas lives;
  final int xp;
  final Sequencia streak;

  /// Tema escolhido no J02.
  final String categoryId;

  /// Já completou a primeira lição (o splash passa a abrir a trilha).
  final bool firstLessonDone;

  /// Já viu o convite para criar perfil (H42).
  final bool savePromptSeen;

  /// Nível e passo atuais da trilha.
  final PosicaoTrilha trail;

  ProgressoConvidado copyWith({
    Vidas? lives,
    int? xp,
    Sequencia? streak,
    String? categoryId,
    bool? firstLessonDone,
    bool? savePromptSeen,
    PosicaoTrilha? trail,
  }) {
    return ProgressoConvidado(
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
