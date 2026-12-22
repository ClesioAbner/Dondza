import '../../../core/widgets/answer_option.dart';
import '../domain/lesson_session.dart';

/// Estado visual da opção [option] na sessão atual.
///
/// Antes de verificar: só a escolhida fica marcada. Depois: a certa fica
/// verde e, se a pessoa errou, a escolhida fica vermelha.
AnswerState answerStateOf(LessonSession session, int option) {
  final chosen = session.selected == option;
  if (!session.answered) {
    return chosen ? AnswerState.selected : AnswerState.idle;
  }
  if (session.question.isCorrect(option)) return AnswerState.correct;
  return chosen ? AnswerState.wrong : AnswerState.idle;
}
