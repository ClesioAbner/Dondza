import '../../../core/nivel_trilha.dart';
import '../domain/licao.dart';
import '../domain/pergunta.dart';

/// Converte o formato do banco de perguntas (`assets/data/perguntas/`,
/// descrito em `assets/data/SCHEMA.md`) nas lições que os ecrãs mostram.
abstract final class BancoPerguntas {
  /// Caminho do ficheiro de um nível de uma disciplina.
  static String path(String discipline, NivelTrilha level) =>
      'assets/data/perguntas/$discipline/${level.name}.json';

  /// Texto por cima da frase nas perguntas de completar (B15).
  static const fillBlankPrompt = 'Completa a frase.';

  /// Rótulo das perguntas de verdadeiro ou falso (B14).
  static const trueFalseTopic = 'VERDADEIRO OU FALSO';

  /// As lições de um ficheiro de nível.
  static List<Licao> lessons(Map<String, Object?> json) => [
    for (final item in json['licoes']! as List<Object?>)
      lesson(item! as Map<String, Object?>),
  ];

  /// Uma lição. O título, em maiúsculas, é o rótulo das perguntas.
  static Licao lesson(Map<String, Object?> json) {
    final title = json['titulo']! as String;
    return Licao(
      id: json['id']! as String,
      title: title,
      questions: [
        for (final item in json['perguntas']! as List<Object?>)
          question(item! as Map<String, Object?>, topic: title.toUpperCase()),
      ],
    );
  }

  /// Uma pergunta: `multipla` (B10), `vf` (B14) ou `completar` (B15).
  static Pergunta question(Map<String, Object?> json, {required String topic}) {
    final prompt = json['enunciado']! as String;
    final explanation = json['explicacao']! as String;
    List<String> options() => [
      for (final o in json['opcoes']! as List<Object?>) o! as String,
    ];

    return switch (json['tipo']) {
      'multipla' => Pergunta(
        type: TipoPergunta.multipleChoice,
        topic: topic,
        prompt: prompt,
        options: options(),
        answer: json['correta']! as int,
        explanation: explanation,
      ),
      'vf' => Pergunta(
        type: TipoPergunta.trueFalse,
        topic: trueFalseTopic,
        prompt: prompt,
        options: Pergunta.trueFalseOptions,
        // 0 = Verdadeiro, 1 = Falso.
        answer: json['correta']! as bool ? 0 : 1,
        explanation: explanation,
      ),
      'completar' => Pergunta(
        type: TipoPergunta.fillBlank,
        topic: topic,
        prompt: fillBlankPrompt,
        sentence: prompt,
        options: options(),
        answer: json['correta']! as int,
        explanation: explanation,
      ),
      final other => throw FormatException(
        'Tipo de pergunta desconhecido: $other',
      ),
    };
  }

  /// O teste final de um nível: as perguntas vêm, à vez, de todas as
  /// lições (a 1.ª da lição 1, a 2.ª da lição 2, …), e mantêm a mistura
  /// de tipos de uma lição normal.
  static Licao finalTest(List<Licao> lessons, String title) {
    final size = lessons.first.questions.length;
    return Licao(
      id: '${lessons.first.id}-teste',
      title: title,
      questions: [
        for (var i = 0; i < size; i++) lessons[i % lessons.length].questions[i],
      ],
    );
  }
}
