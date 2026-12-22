import 'package:flutter/widgets.dart';

/// Em que lista do K07 aparece um amigo.
enum GrupoAmigo { online, turma }

/// Um adversário ou amigo (K01–K07).
@immutable
class Pessoa {
  const Pessoa({
    required this.id,
    required this.name,
    required this.article,
    required this.level,
    required this.accuracy,
    required this.detail,
    this.photo,
    this.online = false,
    this.group,
  });

  factory Pessoa.fromJson(Map<String, Object?> json) => Pessoa(
    id: json['id']! as String,
    name: json['name']! as String,
    article: json['article']! as String,
    level: json['level']! as int,
    accuracy: json['accuracy']! as int,
    detail: json['detail']! as String,
    photo: json['photo'] as String?,
    online: json['online'] as bool? ?? false,
    group: switch (json['group']) {
      final String name => GrupoAmigo.values.byName(name),
      _ => null,
    },
  );

  final String id;
  final String name;

  /// «o» ou «a», como nos textos do design («O Beto já respondeu»). Vem
  /// dos dados: a app não adivinha o género pelo nome.
  final String article;
  final int level;

  /// Percentagem de respostas certas.
  final int accuracy;

  /// Linha por baixo do nome no K07 (ex.: «10ª B, nível 8», «Ontem»).
  final String detail;

  /// Foto de exemplo (`assets/img/<photo>.jpg`); `null` mostra a inicial.
  final String? photo;
  final bool online;

  /// Lista do K07; `null` não aparece lá.
  final GrupoAmigo? group;

  /// «o Beto», «a Cátia».
  String get withArticle => '$article $name';

  /// «O Beto», «A Cátia» (no início da frase).
  String get withArticleCapitalized => '${article.toUpperCase()} $name';

  String get initial => name.characters.first.toUpperCase();
}
