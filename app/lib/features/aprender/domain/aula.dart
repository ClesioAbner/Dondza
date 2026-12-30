/// O que se aprende antes da Marra de um passo: a explicação no quadro
/// (Percebe) e a pergunta de aquecimento (Experimenta).
///
/// Vem do passo (`assets/data/passos`); de `assets/data/aprender` vêm o
/// nome da disciplina e os três temas do Português.
library;

import '../../caminho/domain/passo.dart';
import 'aquecimento.dart';

export 'aquecimento.dart';

/// A explicação do tema, no quadro de giz: uma imagem ([quadro]) ou
/// linhas escritas pela app ([linhas]).
class Explicacao {
  const Explicacao({
    required this.assunto,
    required this.descricaoQuadro,
    required this.pose,
    required this.fala,
    this.quadro,
    this.linhas = const [],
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

  /// O desenho, transparente, em `assets/img/quadros/`; `null` quando o
  /// quadro é escrito a giz ([linhas]).
  final String? quadro;

  /// As linhas do quadro escrito a giz (`quadro_linhas`).
  final List<LinhaQuadro> linhas;

  /// O que o quadro mostra, para o leitor de ecrã.
  final String descricaoQuadro;

  /// A pose do Dondo ao lado do quadro (`boa`, `ola`, `pensa`…), o
  /// nome de `PoseDondo`.
  final String pose;

  /// O que o Dondo diz no balão.
  final String fala;
}

/// Tudo o que um passo ensina antes da Marra.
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

  /// A aula do [passo] da [disciplina]. O passo com o mesmo quadro da
  /// disciplina usa os aquecimentos dela (o Português tem três temas).
  factory Aula.doPasso(Aula disciplina, Passo passo) {
    final quadro = switch (passo.quadro) {
      final nome? => 'quadros/$nome',
      null => null,
    };
    final mesmoQuadro =
        quadro != null && quadro == disciplina.explicacao.quadro;
    return Aula(
      idFluxo: disciplina.idFluxo,
      nome: disciplina.nome,
      visual: passo.visual ?? visualOmissao,
      explicacao: Explicacao(
        assunto: passo.assunto,
        quadro: quadro,
        linhas: passo.linhasQuadro,
        descricaoQuadro: passo.descricaoQuadro ?? lerLinhas(passo.linhasQuadro),
        pose: passo.dondo,
        fala: passo.fala,
      ),
      aquecimentos: mesmoQuadro
          ? disciplina.aquecimentos
          : List.unmodifiable([?passo.aquecimento]),
    );
  }

  /// Um passo sem `visual` usa o papel quadriculado, só com texto.
  static const visualOmissao = 'papel_quadriculado';

  /// O quadro escrito a giz, para o leitor de ecrã: as linhas, por ordem.
  static String lerLinhas(List<LinhaQuadro> linhas) => [
    for (final linha in linhas)
      if (!linha.separador && linha.texto.isNotEmpty) linha.texto,
  ].join('. ');

  /// O id longo do fluxo (`matematica`), igual a `Disciplina.idFluxo`.
  final String idFluxo;
  final String nome;

  /// O desenho do miolo de Experimenta (`papel_quadriculado`, `balao`…).
  final String visual;
  final Explicacao explicacao;

  /// Uma pergunta, ou uma por tema (Português). Pode estar vazia: então o
  /// Percebe vai directo à Marra.
  final List<Aquecimento> aquecimentos;
}
