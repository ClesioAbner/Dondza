import '../../lesson/domain/licao.dart';
import '../../lesson/domain/pergunta.dart';
import 'desafios.dart';
import 'partida.dart';

/// A revisão dos erros de uma batalha (K05 «Rever as 2 que erraste»):
/// as rondas erradas passam a uma lição curta, aberta no painel do B12.
extension RevisaoPartida on Partida {
  /// Rondas em que erraste (ou acabou o tempo); as saltadas não contam.
  List<int> get wrongRounds => [
    for (final (i, right) in mine.indexed)
      if (right == false) i,
  ];

  /// As perguntas erradas, como lição; [topic] é o rótulo por cima
  /// (ex.: «CULTURA»).
  Licao reviewLesson(String topic) => Licao(
    id: 'revisao-batalha',
    title: 'Rever',
    questions: [
      for (final i in wrongRounds) questions[i].asLessonQuestion(topic),
    ],
  );

  /// A opção que escolheste em cada ronda errada (`null` = tempo esgotado).
  List<int?> get reviewChoices => [for (final i in wrongRounds) myChoices[i]];
}

extension on PerguntaBatalha {
  Pergunta asLessonQuestion(String topic) => Pergunta(
    type: TipoPergunta.multipleChoice,
    topic: topic,
    prompt: text,
    options: options,
    answer: correct,
    explanation: fact,
  );
}
