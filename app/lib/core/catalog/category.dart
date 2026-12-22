import 'package:flutter/foundation.dart';

import '../assets.dart';

/// Um tema que se pode escolher no J02 (ex.: «Cultura geral»).
@immutable
class Category {
  const Category({
    required this.id,
    required this.name,
    required this.subtitle,
  });

  factory Category.fromJson(Map<String, Object?> json) => Category(
    id: json['id']! as String,
    name: json['name']! as String,
    subtitle: json['subtitle']! as String,
  );

  final String id;
  final String name;
  final String subtitle;

  /// Ícone do tema em `assets/img/ic_<id>.png`.
  String get icon => DzImages.category(id);
}

/// Os temas disponíveis e a nota sobre os que ainda não existem.
@immutable
class CategoryCatalog {
  const CategoryCatalog({required this.categories, required this.comingSoon});

  factory CategoryCatalog.fromJson(Map<String, Object?> json) =>
      CategoryCatalog(
        categories: [
          for (final item in json['categories']! as List<Object?>)
            Category.fromJson(item! as Map<String, Object?>),
        ],
        comingSoon: json['comingSoon']! as String,
      );

  final List<Category> categories;
  final String comingSoon;

  /// O tema com [id], ou o primeiro se não existir.
  Category byId(String id) =>
      categories.firstWhere((c) => c.id == id, orElse: () => categories.first);
}
