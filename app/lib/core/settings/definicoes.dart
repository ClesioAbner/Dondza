import 'package:flutter/foundation.dart';

/// Quem pode desafiar a pessoa para uma batalha (Privacidade).
enum QuemDesafia {
  todos('Todos'),
  amigos('Amigos'),
  ninguem('Ninguém');

  const QuemDesafia(this.label);

  final String label;
}

/// As escolhas da Privacidade. Ficam no telemóvel; com servidor, é ele que
/// as aplica (quem te pode desafiar, quem te vê na liga).
@immutable
class Definicoes {
  const Definicoes({
    this.whoCanChallenge = QuemDesafia.amigos,
    this.showInLeague = true,
    this.friendsOnlyProfile = true,
    this.showGrade = false,
  });

  factory Definicoes.fromJson(Map<String, Object?> json) {
    const base = Definicoes();
    bool flag(String key, bool fallback) => json[key] as bool? ?? fallback;
    return Definicoes(
      whoCanChallenge: QuemDesafia.values.firstWhere(
        (v) => v.name == json['whoCanChallenge'],
        orElse: () => base.whoCanChallenge,
      ),
      showInLeague: flag('showInLeague', base.showInLeague),
      friendsOnlyProfile: flag('friendsOnlyProfile', base.friendsOnlyProfile),
      showGrade: flag('showGrade', base.showGrade),
    );
  }

  final QuemDesafia whoCanChallenge;

  /// Os outros vêem o nome e o XP na Liga.
  final bool showInLeague;
  final bool friendsOnlyProfile;
  final bool showGrade;

  Definicoes copyWith({
    QuemDesafia? whoCanChallenge,
    bool? showInLeague,
    bool? friendsOnlyProfile,
    bool? showGrade,
  }) {
    return Definicoes(
      whoCanChallenge: whoCanChallenge ?? this.whoCanChallenge,
      showInLeague: showInLeague ?? this.showInLeague,
      friendsOnlyProfile: friendsOnlyProfile ?? this.friendsOnlyProfile,
      showGrade: showGrade ?? this.showGrade,
    );
  }

  Map<String, Object?> toJson() => {
    'whoCanChallenge': whoCanChallenge.name,
    'showInLeague': showInLeague,
    'friendsOnlyProfile': friendsOnlyProfile,
    'showGrade': showGrade,
  };
}
