/// Os números do Perfil: dias seguidos, XP, lugar na liga e as medalhas.
/// O XP e a liga são contados no servidor (regras do fluxo); por agora vêm
/// dos dados de exemplo.
library;

class NumerosPerfil {
  const NumerosPerfil({
    required this.diasSeguidos,
    required this.xp,
    required this.lugarLiga,
    required this.medalhas,
  });

  factory NumerosPerfil.fromJson(Map<String, Object?> json) => NumerosPerfil(
    diasSeguidos: json['diasSeguidos']! as int,
    xp: json['xp']! as int,
    lugarLiga: json['lugarLiga']! as int,
    medalhas: [
      for (final item in json['medalhas']! as List<Object?>)
        MedalhaGanha.fromJson(item! as Map<String, Object?>),
    ],
  );

  final int diasSeguidos;
  final int xp;

  /// 1 é o primeiro.
  final int lugarLiga;

  /// As últimas ganhas; o Perfil mostra as 4 primeiras.
  final List<MedalhaGanha> medalhas;

  /// «12.º».
  String get textoLugar => '$lugarLiga.º';

  /// «12.º lugar esta semana».
  String get textoLiga => '$textoLugar lugar esta semana';

  /// «dias seguidos» (ou «dia seguido»).
  String get rotuloDias => diasSeguidos == 1 ? 'dia seguido' : 'dias seguidos';
}

/// Uma medalha ganha: «Campeão» com o troféu.
class MedalhaGanha {
  const MedalhaGanha({required this.nome, required this.imagem});

  factory MedalhaGanha.fromJson(Map<String, Object?> json) => MedalhaGanha(
    nome: json['nome']! as String,
    imagem: json['imagem']! as String,
  );

  final String nome;

  /// Ficheiro em `assets/img/`.
  final String imagem;
}
