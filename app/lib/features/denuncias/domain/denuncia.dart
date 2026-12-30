/// «Há um erro nesta pergunta» (secção 14, `3-ha-um-erro`): o que a pessoa
/// diz de uma pergunta. Chega ao painel do admin com a pergunta, o motivo
/// e a origem, nunca com o documento.
library;

/// O que se passa com a pergunta.
enum MotivoDenuncia {
  respostaErrada('A resposta certa está errada'),
  naoSePercebe('Não se percebe'),

  /// Só na sessão de estudo.
  naoEDoDocumento('Não é do meu documento'),

  /// Esconde logo a pergunta.
  ofensiva('É ofensiva');

  const MotivoDenuncia(this.texto);

  final String texto;

  /// Os motivos de uma pergunta da app ou de um [documento] da pessoa.
  static List<MotivoDenuncia> para({required bool documento}) => [
    for (final motivo in values)
      if (documento || motivo != naoEDoDocumento) motivo,
  ];
}

/// De onde vem a pergunta.
enum OrigemDenuncia {
  /// Das perguntas da app (os passos das disciplinas).
  app,

  /// De um documento da pessoa (sessão de estudo).
  documento,
}

class Denuncia {
  const Denuncia({
    required this.idPergunta,
    required this.enunciado,
    required this.motivo,
    required this.origem,
  });

  final String idPergunta;
  final String enunciado;
  final MotivoDenuncia motivo;
  final OrigemDenuncia origem;
}
