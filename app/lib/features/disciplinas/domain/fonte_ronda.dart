/// De onde vêm as perguntas de uma ronda.
sealed class FonteRonda {
  const FonteRonda();
}

/// As perguntas de uma disciplina (Q_xxx).
final class FonteDisciplina extends FonteRonda {
  const FonteDisciplina(this.id);

  final String id;

  @override
  bool operator ==(Object other) => other is FonteDisciplina && other.id == id;

  @override
  int get hashCode => Object.hash(FonteDisciplina, id);
}

/// Os 4 jogos de imagens do menu de Geografia.
enum ModoGeo {
  /// Que bandeira é? (GeoBandeira)
  bandeira('bandeira'),

  /// Toca na bandeira certa (GeoEscolhe)
  escolhe('escolhe'),

  /// Que país tem esta forma? (GeoMapa)
  mapa('mapa'),

  /// Em que país fica este monumento? (GeoCultura)
  cultura('cultura');

  const ModoGeo(this.caminho);

  /// O segmento da rota (`/disciplinas/geo/bandeira`).
  final String caminho;

  static ModoGeo? deCaminho(String? caminho) {
    for (final modo in values) {
      if (modo.caminho == caminho) return modo;
    }
    return null;
  }
}

/// Um jogo de Geografia.
final class FonteGeo extends FonteRonda {
  const FonteGeo(this.modo);

  final ModoGeo modo;

  @override
  bool operator ==(Object other) => other is FonteGeo && other.modo == modo;

  @override
  int get hashCode => Object.hash(FonteGeo, modo);
}
