import 'package:flutter/foundation.dart';

import '../imagens.dart';

/// Um tema que se pode escolher no J02 (ex.: «Cultura geral»).
@immutable
class Tema {
  const Tema({required this.id, required this.name, required this.subtitle});

  factory Tema.fromJson(Map<String, Object?> json) => Tema(
    id: json['id']! as String,
    name: json['name']! as String,
    subtitle: json['subtitle']! as String,
  );

  final String id;
  final String name;
  final String subtitle;

  /// A primeira palavra do nome (ex.: «Cultura»), para rótulos curtos.
  String get shortName => name.split(' ').first;

  /// Ícone do tema em `assets/img/ic_<id>.png`.
  String get icon => Imagens.category(id);
}

/// Os temas disponíveis e a nota sobre os que ainda não existem.
@immutable
class CatalogoTemas {
  const CatalogoTemas({required this.categories, required this.comingSoon});

  factory CatalogoTemas.fromJson(Map<String, Object?> json) => CatalogoTemas(
    categories: [
      for (final item in json['categories']! as List<Object?>)
        Tema.fromJson(item! as Map<String, Object?>),
    ],
    comingSoon: json['comingSoon']! as String,
  );

  final List<Tema> categories;
  final String comingSoon;

  /// O tema com [id], ou o primeiro se não existir.
  Tema byId(String id) =>
      categories.firstWhere((c) => c.id == id, orElse: () => categories.first);
}
