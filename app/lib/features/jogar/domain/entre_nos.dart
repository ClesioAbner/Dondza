/// «Entre vocês» (`GET /amigos/{uid}/entre-nos`): quantas batalhas cada um
/// ganhou contra o outro e como acabou a última.
class EntreNos {
  const EntreNos({
    this.ganhasEle = 0,
    this.ganhasTu = 0,
    this.empates = 0,
    this.ultima,
  });

  /// Sem jogos entre os dois: «Entre vocês» não aparece.
  static const nenhum = EntreNos();

  final int ganhasEle;
  final int ganhasTu;
  final int empates;

  /// A última batalha: quando e quantas certas teve cada um.
  final ({DateTime quando, int ele, int tu})? ultima;

  int get batalhas => ganhasEle + ganhasTu + empates;
  bool get vazio => batalhas == 0;

  /// «7 batalhas».
  String get textoBatalhas =>
      batalhas == 1 ? '1 batalha' : '$batalhas batalhas';

  /// «Nelson, 5 a 4», «Tu, 6 a 4», «Empate, 3 a 3».
  String? resultadoUltima(String nome) => switch (ultima) {
    null => null,
    (:final ele, :final tu, quando: _) when ele > tu => '$nome, $ele a $tu',
    (:final ele, :final tu, quando: _) when tu > ele => 'Tu, $tu a $ele',
    (:final tu, ele: _, quando: _) => 'Empate, $tu a $tu',
  };
}
