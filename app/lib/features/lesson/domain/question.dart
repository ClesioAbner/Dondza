import 'package:flutter/foundation.dart';

import '../../../core/dondo.dart';

/// Formatos de pergunta: escolha múltipla (B10), verdadeiro ou falso (B14)
/// e completar a frase (B15).
enum QuestionType { multipleChoice, trueFalse, fillBlank }

/// Uma pergunta da lição. Em todos os formatos a resposta é o índice de
/// uma das [options] (no V ou F: 0 = Verdadeiro, 1 = Falso).
@immutable
class Question {
  const Question({
    required this.type,
    required this.topic,
    required this.prompt,
    required this.options,
    required this.answer,
    required this.explanation,
    this.wrongExplanations = const {},
    this.sentence,
    this.bonus = false,
    this.mascot = DondoPose.pensa,
  });

  factory Question.fromJson(Map<String, Object?> json) {
    final type = QuestionType.values.byName(json['type']! as String);
    return Question(
      type: type,
      topic: json['topic']! as String,
      prompt: json['prompt']! as String,
      options: type == QuestionType.trueFalse
          ? trueFalseOptions
          : [for (final o in json['options']! as List<Object?>) o! as String],
      answer: json['answer']! as int,
      explanation: json['explanation']! as String,
      wrongExplanations: {
        for (final MapEntry(:key, :value)
            in (json['wrongExplanations'] as Map<String, Object?>? ?? {})
                .entries)
          int.parse(key): value! as String,
      },
      sentence: json['sentence'] as String?,
      bonus: json['bonus'] as bool? ?? false,
      mascot: DondoPose.values.byName(json['mascot'] as String? ?? 'pensa'),
    );
  }

  static const trueFalseOptions = ['Verdadeiro', 'Falso'];

  /// Marca do espaço em branco na [sentence].
  static const blank = '___';

  final QuestionType type;

  /// Rótulo em maiúsculas por cima da pergunta (ex.: «PORTUGUÊS»).
  final String topic;
  final String prompt;
  final List<String> options;
  final int answer;
  final String explanation;

  /// Explicação própria para uma opção errada (por índice).
  final Map<int, String> wrongExplanations;

  /// Frase com [blank], só nas perguntas de completar.
  final String? sentence;

  /// Pergunta bónus (mostra «BÓNUS» em vez de «3 DE 5»).
  final bool bonus;

  /// Pose do Dondo enquanto se responde.
  final DondoPose mascot;

  String get correctOption => options[answer];

  bool isCorrect(int option) => option == answer;

  /// A explicação certa para quem escolheu [option].
  String explanationFor(int option) => isCorrect(option)
      ? explanation
      : wrongExplanations[option] ?? explanation;
}
