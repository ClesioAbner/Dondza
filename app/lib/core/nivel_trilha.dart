/// Os três níveis da trilha. Cada nível muda a forma dos nós
/// (HANDOFF §7, `NoTrilha`).
enum NivelTrilha {
  /// Nível 1: nós redondos.
  iniciante('Iniciante', 1),

  /// Nível 2: nós em quadrado arredondado.
  medio('Médio', 2),

  /// Nível 3: nós em losango laranja e 2× XP.
  dificil('Difícil', 3);

  const NivelTrilha(this.texto, this.numero);

  /// Nome mostrado (com acentos).
  final String texto;

  /// 1, 2 ou 3.
  final int numero;

  /// O nível seguinte, ou `null` no Difícil.
  NivelTrilha? get seguinte => numero < 3 ? NivelTrilha.values[numero] : null;

  /// Multiplicador de XP (Difícil = 2×).
  int get multiplicadorXp => this == dificil ? 2 : 1;
}
