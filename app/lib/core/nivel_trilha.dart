/// Os três níveis de cada disciplina, com 5 passos cada.
enum NivelTrilha {
  iniciante('Iniciante', 1),

  medio('Médio', 2),

  dificil('Difícil', 3);

  const NivelTrilha(this.texto, this.numero);

  /// Nome mostrado (com acentos).
  final String texto;

  /// 1, 2 ou 3.
  final int numero;

  /// O nível seguinte, ou `null` no Difícil.
  NivelTrilha? get seguinte => numero < 3 ? NivelTrilha.values[numero] : null;

  /// O nível pelo nome dos dados («Iniciante», «Médio»…).
  static NivelTrilha deTexto(String texto) => values.firstWhere(
    (n) => n.texto == texto || n.name == texto,
    orElse: () => throw FormatException('Nível desconhecido: $texto'),
  );

  /// Multiplicador de XP (Difícil = 2×).
  int get multiplicadorXp => this == dificil ? 2 : 1;
}
