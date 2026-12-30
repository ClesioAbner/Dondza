/// Quem joga: tu, o adversário de uma batalha ou um colega numa sala.
class Jogador {
  const Jogador({
    required this.id,
    required this.nome,
    required this.iniciais,
    this.foto,
    this.nivel,
    this.vitorias,
    this.bot = false,
  });

  /// Tu, o aluno desta app (sempre «Tu» nos placares).
  static const tu = Jogador(id: 'tu', nome: 'Tu', iniciais: 'Tu');

  /// O Dondo, quando ninguém aparece: é treino e diz sempre que é ele.
  static const dondo = Jogador(
    id: 'dondo',
    nome: 'Dondo',
    iniciais: 'DO',
    bot: true,
  );

  final String id;

  /// «Adélia».
  final String nome;

  /// «AD», no círculo do placar.
  final String iniciais;

  /// Fotografia de exemplo em `assets/img/<foto>.jpg`; sem ela, a primeira letra do nome.
  final String? foto;

  /// «Iniciante», como o servidor o diz.
  final String? nivel;

  /// As batalhas que já ganhou, como o servidor as conta.
  final int? vitorias;

  /// O Dondo (ou outro bot): nunca se apresenta como uma pessoa.
  final bool bot;

  bool get souEu => id == tu.id;

  @override
  bool operator ==(Object other) => other is Jogador && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
