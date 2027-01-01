/// Os números do Perfil: dias seguidos, batalhas ganhas, XP, lugar na liga
/// e as medalhas. São contados no servidor (regras do fluxo); por agora vêm
/// dos dados de exemplo. Os passos feitos vêm dos caminhos.
library;

class NumerosPerfil {
  const NumerosPerfil({
    required this.diasSeguidos,
    this.batalhasGanhas = 0,
    this.batalhas = 0,
    this.turmas = 0,
    required this.xp,
    required this.lugarLiga,
    required this.medalhas,
  });

  factory NumerosPerfil.fromJson(Map<String, Object?> json) => NumerosPerfil(
    diasSeguidos: json['diasSeguidos']! as int,
    batalhasGanhas: json['batalhasGanhas'] as int? ?? 0,
    batalhas: json['batalhas'] as int? ?? 0,
    turmas: json['turmas'] as int? ?? 0,
    xp: json['xp']! as int,
    lugarLiga: json['lugarLiga']! as int,
    medalhas: [
      for (final item in json['medalhas']! as List<Object?>)
        Medalha.fromJson(item! as Map<String, Object?>),
    ],
  );

  /// Um dia conta com 10 perguntas respondidas ou com a meta diária.
  final int diasSeguidos;
  final int batalhasGanhas;

  /// Todas as batalhas jogadas («Os teus dados»).
  final int batalhas;

  /// As turmas em que está.
  final int turmas;
  final int xp;

  /// 1 é o primeiro.
  final int lugarLiga;

  /// Todas as medalhas, as ganhas primeiro (as mais recentes à frente).
  final List<Medalha> medalhas;

  /// As que já ganhou; o Perfil mostra as 4 primeiras.
  List<Medalha> get ganhas => [...medalhas.where((m) => m.ganha)];

  /// As que ainda faltam (Medalhas: «Por ganhar»).
  List<Medalha> get porGanhar => [...medalhas.where((m) => !m.ganha)];

  /// «12.º».
  String get textoLugar => '$lugarLiga.º';

  /// «dias seguidos» (ou «dia seguido»).
  String get rotuloDias => diasSeguidos == 1 ? 'dia seguido' : 'dias seguidos';

  /// «batalhas ganhas» (ou «batalha ganha»).
  String get rotuloBatalhas =>
      batalhasGanhas == 1 ? 'batalha ganha' : 'batalhas ganhas';
}

/// Uma medalha: «Campeão», com o troféu e o que é preciso para a ganhar.
class Medalha {
  const Medalha({
    required this.nome,
    required this.imagem,
    required this.como,
    required this.ganha,
  });

  factory Medalha.fromJson(Map<String, Object?> json) => Medalha(
    nome: json['nome']! as String,
    imagem: json['imagem']! as String,
    como: json['como']! as String,
    ganha: json['ganha']! as bool,
  );

  final String nome;

  /// Ficheiro em `assets/img/`.
  final String imagem;

  /// Como se ganha: «Joga 30 dias seguidos».
  final String como;
  final bool ganha;
}
