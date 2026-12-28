/// O que se aprende antes de praticar numa disciplina
/// (`actualizacao-fluxo → dados/disciplinas.json`): a explicação no quadro
/// (Percebe) e a pergunta de aquecimento (Experimenta).
library;

/// A explicação do tema, desenhada no quadro de giz.
class Explicacao {
  const Explicacao({
    required this.assunto,
    required this.quadro,
    required this.descricaoQuadro,
    required this.pose,
    required this.fala,
  });

  factory Explicacao.deJson(Map<String, dynamic> json) => Explicacao(
    assunto: json['assunto'] as String,
    quadro: 'quadros/${json['quadro'] as String}',
    descricaoQuadro: json['descricao_do_quadro'] as String,
    pose: json['dondo'] as String? ?? 'boa',
    fala: json['fala'] as String,
  );

  /// O título do tema («Ao quadrado»).
  final String assunto;

  /// O desenho, transparente, em `assets/img/quadros/`.
  final String quadro;

  /// O que o desenho mostra, para o leitor de ecrã.
  final String descricaoQuadro;

  /// A pose do Dondo ao lado do quadro (`boa`, `ola`, `pensa`…), o
  /// nome de `PoseDondo`.
  final String pose;

  /// O que o Dondo diz no balão.
  final String fala;
}

/// Uma pergunta de aquecimento. [texto] tem `{r}` no sítio da resposta.
/// É só para treinar: não dá XP nem mexe no progresso.
class Aquecimento {
  const Aquecimento({
    required this.texto,
    required this.opcoes,
    required this.certa,
    required this.explicacao,
    this.tema,
  });

  factory Aquecimento.deJson(Map<String, dynamic> json) => Aquecimento(
    tema: json['nome'] as String?,
    texto: json['texto'] as String,
    opcoes: List<String>.unmodifiable(json['opcoes'] as List),
    certa: json['certa'] as int,
    explicacao: json['explicacao'] as String,
  );

  /// A marca do sítio da resposta em [texto].
  static const marca = '{r}';

  /// O tema, nas disciplinas com vários (Português: «Gramática»…).
  final String? tema;
  final String texto;
  final List<String> opcoes;
  final int certa;
  final String explicacao;

  bool acertou(int escolhida) => escolhida == certa;
}

/// Tudo o que uma disciplina ensina antes do quiz.
class Aula {
  const Aula({
    required this.idFluxo,
    required this.nome,
    required this.visual,
    required this.explicacao,
    required this.aquecimentos,
  });

  /// Lê um item do JSON. Português traz `temas`; as outras, uma `pergunta`.
  factory Aula.deJson(Map<String, dynamic> json) {
    final temas = json['temas'] as List?;
    final perguntas = temas ?? [json['pergunta']];
    return Aula(
      idFluxo: json['id'] as String,
      nome: json['nome'] as String,
      visual: json['visual'] as String,
      explicacao: Explicacao.deJson(
        json['explicacao_inicial'] as Map<String, dynamic>,
      ),
      aquecimentos: List.unmodifiable([
        for (final pergunta in perguntas)
          Aquecimento.deJson(pergunta as Map<String, dynamic>),
      ]),
    );
  }

  /// O id longo do fluxo (`matematica`), igual a `Disciplina.idFluxo`.
  final String idFluxo;
  final String nome;

  /// O desenho do miolo de Experimenta (`papel_quadriculado`, `balao`…).
  final String visual;
  final Explicacao explicacao;

  /// Uma pergunta, ou uma por tema (Português).
  final List<Aquecimento> aquecimentos;
}
