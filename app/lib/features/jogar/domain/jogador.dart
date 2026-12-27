/// Quem joga: tu, o adversário de uma batalha ou um colega numa sala.
class Jogador {
  const Jogador({required this.id, required this.nome, required this.iniciais});

  /// Tu, o aluno desta app (sempre «Tu» nos placares).
  static const tu = Jogador(id: 'tu', nome: 'Tu', iniciais: 'Tu');

  final String id;

  /// «Adélia».
  final String nome;

  /// «AD», no círculo do placar.
  final String iniciais;

  bool get souEu => id == tu.id;

  @override
  bool operator ==(Object other) => other is Jogador && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
