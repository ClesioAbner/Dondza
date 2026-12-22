import '../../../core/widgets/opcao_resposta.dart';
import '../domain/sessao_licao.dart';

/// Estado visual da opção [option] na sessão atual.
///
/// Antes de verificar: só a escolhida fica marcada. Depois: a certa fica
/// verde e, se a pessoa errou, a escolhida fica vermelha.
EstadoResposta answerStateOf(SessaoLicao session, int option) {
  final chosen = session.selected == option;
  if (!session.answered) {
    return chosen ? EstadoResposta.selected : EstadoResposta.idle;
  }
  if (session.question.isCorrect(option)) return EstadoResposta.correct;
  return chosen ? EstadoResposta.wrong : EstadoResposta.idle;
}
