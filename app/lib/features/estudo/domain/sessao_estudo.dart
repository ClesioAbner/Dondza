import '../../disciplinas/domain/pergunta_quiz.dart';
import 'estudo.dart';

/// Uma sessão de estudo de um documento (QuizDoc, Aberta): as perguntas
/// por responder, uma de cada vez.
///
/// Escolha múltipla: escolher → Verificar → certa ou errada → Continuar.
/// Aberta: escrever → Comparar resposta → a resposta do documento →
/// Continuar.
class SessaoEstudo {
  const SessaoEstudo({
    required this.documento,
    required this.perguntas,
    this.antes = 0,
    this.indice = 0,
    this.escolhida,
    this.texto = '',
    this.correcao,
    this.correcaoAberta,
    this.certas = 0,
    this.respondidas = 0,
  });

  /// O documento como estava no início.
  final DocumentoEstudo documento;

  /// As perguntas desta sessão.
  final List<PerguntaEstudo> perguntas;

  /// As já respondidas antes (ao continuar um documento): a contagem
  /// «4/10» começa nelas.
  final int antes;

  /// A pergunta em jogo (igual ao número de [perguntas] no fim).
  final int indice;

  final int? escolhida;

  /// O que o aluno escreveu na pergunta aberta.
  final String texto;

  /// A correcção da escolha múltipla, depois de «Verificar».
  final Correcao? correcao;

  /// A correcção da aberta, depois de «Comparar resposta».
  final CorrecaoAberta? correcaoAberta;

  /// As certas e as respondidas desta sessão (as reportadas não contam).
  final int certas;
  final int respondidas;

  bool get terminada => indice >= perguntas.length;
  bool get verificada => correcao != null || correcaoAberta != null;
  PerguntaEstudo get atual => perguntas[indice];

  /// O número da pergunta em jogo («3» em «3/10»).
  int get numero => antes + indice + 1;
  int get total => antes + perguntas.length;

  /// Já se pode verificar: uma opção escolhida ou alguma coisa escrita.
  bool get podeVerificar =>
      !terminada &&
      !verificada &&
      (atual.aberta ? texto.trim().isNotEmpty : escolhida != null);

  SessaoEstudo _com({
    int? indice,
    int? escolhida,
    String? texto,
    Correcao? correcao,
    CorrecaoAberta? correcaoAberta,
    int? certas,
    int? respondidas,
  }) {
    return SessaoEstudo(
      documento: documento,
      perguntas: perguntas,
      antes: antes,
      indice: indice ?? this.indice,
      escolhida: escolhida,
      texto: texto ?? '',
      correcao: correcao,
      correcaoAberta: correcaoAberta,
      certas: certas ?? this.certas,
      respondidas: respondidas ?? this.respondidas,
    );
  }

  SessaoEstudo escolher(int opcao) =>
      terminada || verificada || atual.aberta ? this : _com(escolhida: opcao);

  SessaoEstudo escrever(String texto) =>
      terminada || verificada || !atual.aberta ? this : _com(texto: texto);

  SessaoEstudo corrigir(Correcao correcao) {
    if (terminada || verificada) return this;
    return _com(
      escolhida: correcao.escolhida,
      correcao: correcao,
      certas: certas + (correcao.certa ? 1 : 0),
      respondidas: respondidas + 1,
    );
  }

  SessaoEstudo corrigirAberta(CorrecaoAberta correcao) {
    if (terminada || verificada) return this;
    return _com(
      texto: texto,
      correcaoAberta: correcao,
      certas: certas + (correcao.certa ? 1 : 0),
      respondidas: respondidas + 1,
    );
  }

  /// A pergunta seguinte, depois de verificar.
  SessaoEstudo seguinte() => verificada ? _com(indice: indice + 1) : this;

  /// Passa à seguinte sem resposta (a pergunta foi reportada).
  SessaoEstudo saltar() => terminada ? this : _com(indice: indice + 1);
}
