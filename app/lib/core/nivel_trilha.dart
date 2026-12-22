/// Os três níveis da trilha. Cada nível muda a forma dos nós
/// (HANDOFF §7, `NoTrilha`).
enum NivelTrilha {
  /// Nível 1: nós redondos.
  iniciante('Iniciante', 1),

  /// Nível 2: nós em quadrado arredondado.
  medio('Médio', 2),

  /// Nível 3: nós em losango laranja e 2× XP.
  dificil('Difícil', 3);

  const NivelTrilha(this.label, this.number);

  /// Nome mostrado (com acentos).
  final String label;

  /// 1, 2 ou 3.
  final int number;

  /// O nível seguinte, ou `null` no Difícil.
  NivelTrilha? get next => number < 3 ? NivelTrilha.values[number] : null;

  /// Multiplicador de XP (Difícil = 2×).
  int get xpMultiplier => this == dificil ? 2 : 1;
}
