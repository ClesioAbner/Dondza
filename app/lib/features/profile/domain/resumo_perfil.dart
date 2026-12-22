import 'package:flutter/foundation.dart';

/// Período das estatísticas (E23).
enum Periodo {
  semana('Semana'),
  mes('Mês'),
  sempre('Sempre');

  const Periodo(this.label);

  final String label;
}

/// Uma medalha (E22). [icon] é o nome de um `Icones` ou `logo`.
@immutable
class Medalha {
  const Medalha({required this.name, required this.icon, required this.earned});

  factory Medalha.fromJson(Map<String, Object?> json) => Medalha(
    name: json['name']! as String,
    icon: json['icon']! as String,
    earned: json['earned']! as bool,
  );

  final String name;
  final String icon;
  final bool earned;
}

/// Quanto se acerta num tema (E23).
@immutable
class EstatisticaTema {
  const EstatisticaTema({
    required this.category,
    required this.accuracy,
    required this.answered,
  });

  factory EstatisticaTema.fromJson(Map<String, Object?> json) =>
      EstatisticaTema(
        category: json['category']! as String,
        accuracy: json['accuracy']! as int,
        answered: json['answered']! as int,
      );

  /// Id do tema (ex.: `cultura`).
  final String category;

  /// Percentagem de respostas certas (0–100).
  final int accuracy;
  final int answered;

  /// Abaixo de metade é um ponto fraco: barra vermelha.
  bool get weak => accuracy < 50;
}

/// Pacote de perguntas para jogar sem internet (E25).
@immutable
class PacoteOffline {
  const PacoteOffline({
    required this.category,
    required this.name,
    required this.detail,
    required this.downloaded,
    this.questions = 0,
  });

  factory PacoteOffline.fromJson(Map<String, Object?> json) => PacoteOffline(
    category: json['category']! as String,
    name: json['name']! as String,
    detail: json['detail']! as String,
    downloaded: json['downloaded']! as bool,
    questions: json['questions'] as int? ?? 0,
  );

  final String category;
  final String name;
  final String detail;
  final bool downloaded;

  /// Quantas perguntas tem (F27).
  final int questions;
}

/// O que o servidor diria sobre o perfil: liga, vitórias, medalhas,
/// estatísticas, amigos. Sem backend vem de `assets/data/perfil.json`.
@immutable
class ResumoPerfil {
  const ResumoPerfil({
    required this.league,
    required this.wins,
    required this.accuracy,
    required this.friends,
    required this.friendCode,
    required this.device,
    required this.dataThisWeekMb,
    required this.medals,
    required this.medalTotal,
    required this.nextMedalName,
    required this.nextMedalDays,
    required this.stats,
    required this.offlinePacks,
    required this.grades,
    required this.provinces,
    required this.photos,
  });

  factory ResumoPerfil.fromJson(Map<String, Object?> json) {
    List<T> list<T>(Object? raw, T Function(Map<String, Object?>) item) => [
      for (final e in raw! as List<Object?>) item(e! as Map<String, Object?>),
    ];
    List<String> strings(Object? raw) => (raw! as List<Object?>).cast();
    final next = json['nextMedal']! as Map<String, Object?>;
    final stats = json['stats']! as Map<String, Object?>;
    return ResumoPerfil(
      league: json['league']! as String,
      wins: json['wins']! as int,
      accuracy: json['accuracy']! as int,
      friends: json['friends']! as int,
      friendCode: json['friendCode']! as String,
      device: json['device']! as String,
      dataThisWeekMb: json['dataThisWeekMb']! as int,
      medals: list(json['medals'], Medalha.fromJson),
      medalTotal: json['medalTotal']! as int,
      nextMedalName: next['name']! as String,
      nextMedalDays: next['streakDays']! as int,
      stats: {
        for (final period in Periodo.values)
          period: list(stats[period.name], EstatisticaTema.fromJson),
      },
      offlinePacks: list(json['offlinePacks'], PacoteOffline.fromJson),
      grades: strings(json['grades']),
      provinces: strings(json['provinces']),
      photos: strings(json['avatars']),
    );
  }

  final String league;
  final int wins;

  /// Percentagem de respostas certas em todos os temas.
  final int accuracy;
  final int friends;
  final String friendCode;

  /// Sessão atual (E27).
  final String device;
  final int dataThisWeekMb;
  final List<Medalha> medals;
  final int medalTotal;

  /// Próxima medalha de sequência (E22): nome e dias precisos.
  final String nextMedalName;
  final int nextMedalDays;

  final Map<Periodo, List<EstatisticaTema>> stats;
  final List<PacoteOffline> offlinePacks;

  /// Escolhas do E28.
  final List<String> grades;
  final List<String> provinces;
  final List<String> photos;

  int get medalsEarned => medals.where((m) => m.earned).length;
}
