import 'dart:ui';

/// O mapa de Moçambique de `assets/data/mundo/mapa_mocambique.json`
/// (Natural Earth, domínio público): o contorno de cada província num
/// desenho de 279×452 e o ponto de cada cidade da viagem.
///
/// Os caminhos são convertidos uma só vez, ao ler o ficheiro.
class MapaMocambique {
  const MapaMocambique({
    required this.largura,
    required this.altura,
    required this.provincias,
    required this.cidades,
  });

  factory MapaMocambique.fromJson(Map<String, Object?> json) {
    final provincias = (json['provincias']! as Map).cast<String, String>();
    final rota = (json['rota']! as List).cast<Map<String, Object?>>();
    return MapaMocambique(
      largura: (json['largura']! as num).toDouble(),
      altura: (json['altura']! as num).toDouble(),
      provincias: {
        for (final MapEntry(:key, :value) in provincias.entries)
          key: caminho(value),
      },
      cidades: {
        for (final paragem in rota)
          paragem['cidade']! as String: Offset(
            (paragem['x']! as num).toDouble(),
            (paragem['y']! as num).toDouble(),
          ),
      },
    );
  }

  /// O tamanho do desenho, em unidades do ficheiro.
  final double largura;
  final double altura;

  /// O contorno de cada província («Maputo» junta a cidade e a província).
  final Map<String, Path> provincias;

  /// O ponto de cada cidade da viagem, no mesmo desenho.
  final Map<String, Offset> cidades;

  /// Converte um caminho SVG com só `M`, `L` e `Z` (o que o ficheiro usa).
  static Path caminho(String d) {
    final path = Path();
    final partes = RegExp(
      r'([MLZ])|(-?\d*\.?\d+)',
      caseSensitive: false,
    ).allMatches(d);
    String? comando;
    double? x;
    for (final parte in partes) {
      if (parte.group(1) case final letra?) {
        comando = letra.toUpperCase();
        if (comando == 'Z') path.close();
        continue;
      }
      final numero = double.parse(parte.group(2)!);
      if (x == null) {
        x = numero;
        continue;
      }
      if (comando == 'M') {
        path.moveTo(x, numero);
        // Pares a seguir a um M são linhas, como no SVG.
        comando = 'L';
      } else {
        path.lineTo(x, numero);
      }
      x = null;
    }
    return path;
  }
}
