/// Uma pergunta de aquecimento (Experimenta). [texto] tem `{r}` no sítio
/// da resposta. É só para treinar: não dá XP nem conta para passar.
class Aquecimento {
  const Aquecimento({
    required this.texto,
    required this.opcoes,
    required this.certa,
    required this.explicacao,
    this.tema,
  });

  /// Lê o `experimenta` de um passo, ou a `pergunta` (e cada um dos
  /// `temas`) de `assets/data/aprender`.
  factory Aquecimento.deJson(Map<String, dynamic> json) => Aquecimento(
    tema: json['nome'] as String?,
    texto: json['texto'] as String,
    opcoes: List<String>.unmodifiable(json['opcoes'] as List),
    certa: json['certa'] as int,
    explicacao: json['explicacao'] as String? ?? '',
  );

  /// A marca do sítio da resposta em [texto].
  static const marca = '{r}';

  /// O tema, nas disciplinas com vários (Português: «Gramática»…).
  final String? tema;
  final String texto;
  final List<String> opcoes;

  /// A posição da certa em [opcoes].
  final int certa;
  final String explicacao;

  bool acertou(int escolhida) => escolhida == certa;
}
