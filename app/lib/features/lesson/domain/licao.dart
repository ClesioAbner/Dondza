import 'package:flutter/foundation.dart';

import '../../../core/nivel_trilha.dart';
import 'pergunta.dart';

/// Uma lição: uma lista curta de perguntas.
@immutable
class Licao {
  const Licao({required this.id, required this.title, required this.questions});

  factory Licao.fromJson(Map<String, Object?> json) => Licao(
    id: json['id']! as String,
    title: json['title']! as String,
    questions: [
      for (final q in json['questions']! as List<Object?>)
        Pergunta.fromJson(q! as Map<String, Object?>),
    ],
  );

  final String id;
  final String title;
  final List<Pergunta> questions;
}

/// De onde vem a lição e o que vale (dado pela trilha ou pelo X03).
@immutable
class ContextoLicao {
  const ContextoLicao({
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
  final NivelTrilha? level;

  /// Revisão de erros de uma batalha (K05 «Rever»): como a prática, não
  /// custa vidas.
  static const review = ContextoLicao(
    unitTitle: 'Rever',
    number: 1,
    count: 1,
    practice: true,
  );

  /// A mesma lição, mas como prática do X03 (não avança a trilha).
  ContextoLicao asPractice() => ContextoLicao(
    unitTitle: unitTitle,
    number: number,
    count: count,
    xpMultiplier: xpMultiplier,
    practice: true,
    level: level,
  );
}
