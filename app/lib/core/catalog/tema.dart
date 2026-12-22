import 'package:flutter/foundation.dart';

import '../imagens.dart';

/// Um tema ou uma disciplina (ex.: «Cultura geral», «Física»).
@immutable
class Tema {
  const Tema({
    required this.id,
    required this.name,
    required this.subtitle,
    this.iconFile,
  });

  /// Um tema das batalhas e das estatísticas (`categorias.json`).
  factory Tema.fromJson(Map<String, Object?> json) => Tema(
    id: json['id']! as String,
    name: json['name']! as String,
    subtitle: json['subtitle']! as String,
  );

  /// Uma disciplina do banco de perguntas (`disciplinas.json`).
  factory Tema.fromDisciplina(Map<String, Object?> json) => Tema(
    id: json['id']! as String,
    name: json['nome']! as String,
    subtitle: json['descricao']! as String,
    // Sem ícone no design, mostra o globo.
    iconFile: json['icone'] as String? ?? 'ic_cultura.png',
  );

  final String id;
  final String name;
  final String subtitle;

  /// Ficheiro do ícone em `assets/img/`; `null` = `ic_<id>.png`.
  final String? iconFile;

  /// A primeira palavra do nome (ex.: «Cultura»), para rótulos curtos.
  String get shortName => name.split(' ').first;

  /// Caminho do ícone.
  String get icon => switch (iconFile) {
    final file? => Imagens.file(file),
    null => Imagens.category(id),
  };
}

/// Os temas das batalhas e as disciplinas com perguntas (o J02).
@immutable
class CatalogoTemas {
  const CatalogoTemas({
    required this.categories,
    required this.comingSoon,
    this.disciplines = const [],
    this.synonyms = const {},
  });

  /// [categories] vem de `categorias.json` e [disciplines] (com a nota
  /// [comingSoon]) de `disciplinas.json`.
  factory CatalogoTemas.fromJson(
    Map<String, Object?> categories,
    Map<String, Object?> disciplines,
  ) {
    final items = [
      for (final item in disciplines['disciplinas']! as List<Object?>)
        item! as Map<String, Object?>,
    ];
    return CatalogoTemas(
      categories: [
        for (final item in categories['categories']! as List<Object?>)
          Tema.fromJson(item! as Map<String, Object?>),
      ],
      comingSoon: disciplines['emBreve']! as String,
      disciplines: [for (final item in items) Tema.fromDisciplina(item)],
      synonyms: {
        for (final item in items)
          for (final other in item['sinonimos'] as List<Object?>? ?? const [])
            other! as String: item['id']! as String,
      },
    );
  }

  /// Temas das batalhas e das estatísticas.
  final List<Tema> categories;

  /// Disciplinas com lições (escolhem-se no J02).
  final List<Tema> disciplines;

  /// Nota por baixo da grelha do J02.
  final String comingSoon;

  /// Id antigo → id da disciplina que o substitui.
  final Map<String, String> synonyms;

  /// O tema ou a disciplina com [id], ou o primeiro tema se não existir.
  Tema byId(String id) =>
      categories.where((c) => c.id == id).firstOrNull ??
      disciplines.where((d) => d.id == id).firstOrNull ??
      categories.first;

  /// A disciplina de [id] (também por sinónimo), ou `null` se o tema não
  /// tem lições no banco.
  Tema? disciplineFor(String id) {
    final target = synonyms[id] ?? id;
    return disciplines.where((d) => d.id == target).firstOrNull;
  }
}
