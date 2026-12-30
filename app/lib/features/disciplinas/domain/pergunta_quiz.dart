import '../../../core/nivel_trilha.dart';

/// Como a pergunta se mostra no ecrã do jogo.
enum FormaPergunta {
  /// Só o enunciado e as opções (Q_xxx).
  texto,

  /// Uma imagem por cima das opções: bandeira, mapa ou monumento
  /// (GeoBandeira, GeoMapa, GeoCultura).
  imagem,

  /// As opções são 4 bandeiras para tocar (GeoEscolhe).
  escolherImagem,

  /// Uma fotografia de um lugar real, com o crédito por cima (Volta ao
  /// mundo e lugares de Moçambique nas batalhas).
  fotografia,
}

/// Uma pergunta como chega ao cliente: sem a resposta certa. Quem corrige
/// é o repositório ([Correcao]), como fará o servidor.
class PerguntaQuiz {
  const PerguntaQuiz({
    required this.id,
    required this.enunciado,
    required this.opcoes,
    this.nivel,
    this.revisto = false,
    this.forma = FormaPergunta.texto,
    this.imagem,
    this.imagensOpcoes = const [],
    this.credito,
    this.dica,
    this.cultura,
    this.origem,
  });

  /// Estável: o mesmo id em todas as rondas (ex.: `his-007`).
  final String id;
  final String enunciado;

  /// Os textos das opções, já baralhados. Em [FormaPergunta.escolherImagem]
  /// são os nomes lidos pelo leitor de ecrã.
  final List<String> opcoes;

  /// `null` nos modos de Geografia, que não têm nível.
  final NivelTrilha? nivel;

  /// Se um professor já reviu a pergunta (o banco actual ainda não).
  final bool revisto;

  final FormaPergunta forma;

  /// A imagem da pergunta, em `assets/img/`.
  final String? imagem;

  /// As imagens das opções, pela mesma ordem de [opcoes].
  final List<String> imagensOpcoes;

  /// O autor e a licença da [imagem], numa [FormaPergunta.fotografia].
  final String? credito;

  /// A dica que se pode pedir (Volta ao mundo). Não diz a resposta.
  final String? dica;

  /// Numa pergunta de cultura do Duelo de bandeiras, o país dela: o
  /// código (que é o carimbo) e o nome.
  final ({String codigo, String nome})? cultura;

  /// De onde vem, no Sozinho: «Matemática, passo 3».
  final String? origem;
}

/// A correcção de uma resposta.
class Correcao {
  const Correcao({
    required this.escolhida,
    required this.indiceCerto,
    this.explicacao,
  });

  final int escolhida;
  final int indiceCerto;

  /// Porque a certa está certa. Chega com a correcção, nunca antes de
  /// responder; `null` quando a pergunta não tem (Geografia).
  final String? explicacao;

  bool get certa => escolhida == indiceCerto;
}
