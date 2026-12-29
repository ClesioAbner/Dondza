/// O que o mapa da Volta ao mundo mostra além dos lugares
/// (`assets/data/mundo/mapa_linguas_historia.json`): as línguas e os
/// marcos da história.
library;

import 'dart:ui' show Offset;

/// Passa a longitude e a latitude para o desenho do mapa de 279×452
/// (secção 9 do PROMPT).
Offset pontoNoMapa(double lon, double lat) =>
    Offset((lon - 30.2) * 26.18, (-10.45 - lat) * 27.53);

/// Uma língua de Moçambique e onde se fala.
class Lingua {
  const Lingua({
    required this.nome,
    required this.lon,
    required this.lat,
    this.obrigado,
    this.audio,
  });

  factory Lingua.fromJson(Map<String, Object?> json) => Lingua(
    nome: json['nome']! as String,
    lon: (json['lon']! as num).toDouble(),
    lat: (json['lat']! as num).toDouble(),
    obrigado: json['obrigado'] as String?,
    audio: json['audio'] as String?,
  );

  final String nome;
  final double lon;
  final double lat;

  /// «Obrigado» nesta língua, se um falante já o confirmou. Sem ele, só se
  /// mostra o nome: não se inventam traduções.
  final String? obrigado;

  /// O som de «obrigado», quando houver.
  final String? audio;

  Offset get ponto => pontoNoMapa(lon, lat);
}

/// Um marco da história: «1975», «Maputo», e o que aconteceu.
class Marco {
  const Marco({
    required this.ano,
    required this.lugar,
    required this.lon,
    required this.lat,
    required this.texto,
  });

  factory Marco.fromJson(Map<String, Object?> json) => Marco(
    ano: json['ano']! as int,
    lugar: json['lugar']! as String,
    lon: (json['lon']! as num).toDouble(),
    lat: (json['lat']! as num).toDouble(),
    texto: json['texto']! as String,
  );

  final int ano;
  final String lugar;
  final double lon;
  final double lat;
  final String texto;

  /// O nome no mapa: «1975 Maputo».
  String get rotulo => '$ano $lugar';

  Offset get ponto => pontoNoMapa(lon, lat);
}

class LinguasHistoria {
  const LinguasHistoria({required this.linguas, required this.historia});

  factory LinguasHistoria.fromJson(Map<String, Object?> json) =>
      LinguasHistoria(
        linguas: [
          for (final l in json['linguas']! as List)
            Lingua.fromJson(l as Map<String, Object?>),
        ],
        historia: [
          for (final m in json['historia']! as List)
            Marco.fromJson(m as Map<String, Object?>),
        ]..sort((a, b) => a.ano.compareTo(b.ano)),
      );

  final List<Lingua> linguas;

  /// Pela ordem dos anos.
  final List<Marco> historia;
}
