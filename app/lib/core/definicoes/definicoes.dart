import 'package:flutter/foundation.dart';

/// Quem pode desafiar a pessoa para uma batalha (Privacidade).
enum QuemDesafia {
  todos('Todos'),
  amigos('Amigos'),
  ninguem('Ninguém');

  const QuemDesafia(this.texto);

  final String texto;
}

/// As escolhas da Privacidade (e o que já se pediu uma vez). As chaves do JSON ficam como as primeiras
/// versões as guardaram.
/// Ficam no telemóvel; com servidor, é ele que
/// as aplica (quem te pode desafiar, quem te vê na liga).
@immutable
class Definicoes {
  const Definicoes({
    this.quemDesafia = QuemDesafia.amigos,
    this.mostrarNaLiga = true,
    this.perfilSoAmigos = true,
    this.mostrarClasse = false,
    this.avatarPedido = false,
  });

  factory Definicoes.fromJson(Map<String, Object?> json) {
    const base = Definicoes();
    bool sim(String chave, bool omissao) => json[chave] as bool? ?? omissao;
    return Definicoes(
      quemDesafia: QuemDesafia.values.firstWhere(
        (v) => v.name == json['whoCanChallenge'],
        orElse: () => base.quemDesafia,
      ),
      mostrarNaLiga: sim('showInLeague', base.mostrarNaLiga),
      perfilSoAmigos: sim('friendsOnlyProfile', base.perfilSoAmigos),
      mostrarClasse: sim('showGrade', base.mostrarClasse),
      avatarPedido: sim('avatarAsked', base.avatarPedido),
    );
  }

  final QuemDesafia quemDesafia;

  /// Os outros vêem o nome e o XP na Liga.
  final bool mostrarNaLiga;

  /// Só os amigos vêem o perfil.
  final bool perfilSoAmigos;

  /// A classe aparece no perfil.
  final bool mostrarClasse;

  /// O ecrã do avatar já abriu sozinho, na primeira vez em Jogar: não abre
  /// outra vez.
  final bool avatarPedido;

  Definicoes copyWith({
    QuemDesafia? quemDesafia,
    bool? mostrarNaLiga,
    bool? perfilSoAmigos,
    bool? mostrarClasse,
    bool? avatarPedido,
  }) {
    return Definicoes(
      quemDesafia: quemDesafia ?? this.quemDesafia,
      mostrarNaLiga: mostrarNaLiga ?? this.mostrarNaLiga,
      perfilSoAmigos: perfilSoAmigos ?? this.perfilSoAmigos,
      mostrarClasse: mostrarClasse ?? this.mostrarClasse,
      avatarPedido: avatarPedido ?? this.avatarPedido,
    );
  }

  Map<String, Object?> toJson() => {
    'whoCanChallenge': quemDesafia.name,
    'showInLeague': mostrarNaLiga,
    'friendsOnlyProfile': perfilSoAmigos,
    'showGrade': mostrarClasse,
    'avatarAsked': avatarPedido,
  };
}
