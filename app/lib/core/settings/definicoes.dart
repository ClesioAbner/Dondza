import 'package:flutter/foundation.dart';

/// Quem pode desafiar a pessoa para uma batalha (E29).
enum QuemDesafia {
  todos('Todos'),
  amigos('Amigos'),
  ninguem('Ninguém');

  const QuemDesafia(this.label);

  final String label;
}

/// As escolhas de E25 (dados), E26 (notificações) e E29 (privacidade),
/// e o som (E24). Ficam no telemóvel.
@immutable
class Definicoes {
  const Definicoes({
    this.dataSaver = true,
    this.wifiOnly = true,
    this.sound = true,
    this.notifyTurn = true,
    this.notifyChallenges = true,
    this.notifyLeagueEnd = true,
    this.notifyDailyQuestion = false,
    this.whoCanChallenge = QuemDesafia.amigos,
    this.showInLeague = true,
    this.friendsOnlyProfile = true,
    this.showGrade = false,
  });

  factory Definicoes.fromJson(Map<String, Object?> json) {
    const base = Definicoes();
    bool flag(String key, bool fallback) => json[key] as bool? ?? fallback;
    return Definicoes(
      dataSaver: flag('dataSaver', base.dataSaver),
      wifiOnly: flag('wifiOnly', base.wifiOnly),
      sound: flag('sound', base.sound),
      notifyTurn: flag('notifyTurn', base.notifyTurn),
      notifyChallenges: flag('notifyChallenges', base.notifyChallenges),
      notifyLeagueEnd: flag('notifyLeagueEnd', base.notifyLeagueEnd),
      notifyDailyQuestion: flag(
        'notifyDailyQuestion',
        base.notifyDailyQuestion,
      ),
      whoCanChallenge: QuemDesafia.values.firstWhere(
        (v) => v.name == json['whoCanChallenge'],
        orElse: () => base.whoCanChallenge,
      ),
      showInLeague: flag('showInLeague', base.showInLeague),
      friendsOnlyProfile: flag('friendsOnlyProfile', base.friendsOnlyProfile),
      showGrade: flag('showGrade', base.showGrade),
    );
  }

  /// Modo poupança: sem fotos nas perguntas.
  final bool dataSaver;

  /// Pacotes novos só com Wi-Fi.
  final bool wifiOnly;

  /// Som e vibração.
  final bool sound;

  final bool notifyTurn;
  final bool notifyChallenges;
  final bool notifyLeagueEnd;
  final bool notifyDailyQuestion;

  final QuemDesafia whoCanChallenge;
  final bool showInLeague;
  final bool friendsOnlyProfile;
  final bool showGrade;

  Definicoes copyWith({
    bool? dataSaver,
    bool? wifiOnly,
    bool? sound,
    bool? notifyTurn,
    bool? notifyChallenges,
    bool? notifyLeagueEnd,
    bool? notifyDailyQuestion,
    QuemDesafia? whoCanChallenge,
    bool? showInLeague,
    bool? friendsOnlyProfile,
    bool? showGrade,
  }) {
    return Definicoes(
      dataSaver: dataSaver ?? this.dataSaver,
      wifiOnly: wifiOnly ?? this.wifiOnly,
      sound: sound ?? this.sound,
      notifyTurn: notifyTurn ?? this.notifyTurn,
      notifyChallenges: notifyChallenges ?? this.notifyChallenges,
      notifyLeagueEnd: notifyLeagueEnd ?? this.notifyLeagueEnd,
      notifyDailyQuestion: notifyDailyQuestion ?? this.notifyDailyQuestion,
      whoCanChallenge: whoCanChallenge ?? this.whoCanChallenge,
      showInLeague: showInLeague ?? this.showInLeague,
      friendsOnlyProfile: friendsOnlyProfile ?? this.friendsOnlyProfile,
      showGrade: showGrade ?? this.showGrade,
    );
  }

  Map<String, Object?> toJson() => {
    'dataSaver': dataSaver,
    'wifiOnly': wifiOnly,
    'sound': sound,
    'notifyTurn': notifyTurn,
    'notifyChallenges': notifyChallenges,
    'notifyLeagueEnd': notifyLeagueEnd,
    'notifyDailyQuestion': notifyDailyQuestion,
    'whoCanChallenge': whoCanChallenge.name,
    'showInLeague': showInLeague,
    'friendsOnlyProfile': friendsOnlyProfile,
    'showGrade': showGrade,
  };
}
