/// A viagem do Progresso: de Maputo a Pemba, uma província por etapa de
/// XP (`actualizacao-fluxo → 5-progresso`).
library;

/// As regras da viagem, num só sítio.
abstract final class RegrasViagem {
  /// O XP que abre cada província. Ainda pode mudar: o resto vem daqui.
  static const xpPorEtapa = 150;
}

/// Uma paragem da viagem: a cidade e a sua província.
class Paragem {
  const Paragem({
    required this.ordem,
    required this.cidade,
    required this.provincia,
  });

  /// 1 é Maputo.
  final int ordem;
  final String cidade;
  final String provincia;

  /// O XP com que se chega aqui: Maputo logo, depois uma etapa por cidade.
  int get xpParaChegar => (ordem - 1) * RegrasViagem.xpPorEtapa;

  /// «a Beira», mas «Maputo»: a Beira é a única com artigo.
  bool get _comArtigo => cidade == 'Beira';

  /// «Chegaste à» Beira, «Chegaste a» Maputo.
  String get preposicao => _comArtigo ? 'à' : 'a';

  /// «à Beira», «a Maputo».
  String get aCidade => '$preposicao $cidade';

  /// «na Beira», «em Maputo».
  String get naCidade => _comArtigo ? 'na $cidade' : 'em $cidade';

  /// «para a Beira», «para Maputo».
  String get paraCidade => _comArtigo ? 'para a $cidade' : 'para $cidade';
}

/// As 10 paragens, de Maputo a Pemba: uma capital por província.
const rotaMocambique = [
  Paragem(ordem: 1, cidade: 'Maputo', provincia: 'Maputo'),
  Paragem(ordem: 2, cidade: 'Xai-Xai', provincia: 'Gaza'),
  Paragem(ordem: 3, cidade: 'Inhambane', provincia: 'Inhambane'),
  Paragem(ordem: 4, cidade: 'Beira', provincia: 'Sofala'),
  Paragem(ordem: 5, cidade: 'Chimoio', provincia: 'Manica'),
  Paragem(ordem: 6, cidade: 'Tete', provincia: 'Tete'),
  Paragem(ordem: 7, cidade: 'Quelimane', provincia: 'Zambézia'),
  Paragem(ordem: 8, cidade: 'Nampula', provincia: 'Nampula'),
  Paragem(ordem: 9, cidade: 'Lichinga', provincia: 'Niassa'),
  Paragem(ordem: 10, cidade: 'Pemba', provincia: 'Cabo Delgado'),
];

/// Onde vai a viagem com [xp]. A paragem actual é a última a que o XP já
/// chega; depois de Pemba e de mais uma etapa, a viagem fica completa.
class Viagem {
  Viagem({required int xp, this.rota = rotaMocambique})
    : assert(rota.isNotEmpty, 'A viagem precisa de paragens.'),
      xp = xp < 0 ? 0 : xp;

  /// Pela ordem: Maputo primeiro.
  final List<Paragem> rota;
  final int xp;

  /// Ainda sem XP: «Partir».
  bool get porComecar => xp == 0;

  /// O índice da paragem actual em [rota].
  int get indiceActual {
    var indice = 0;
    for (final (i, paragem) in rota.indexed) {
      if (paragem.xpParaChegar <= xp) indice = i;
    }
    return indice;
  }

  Paragem get actual => rota[indiceActual];

  /// A próxima cidade, ou `null` em Pemba.
  Paragem? get seguinte =>
      indiceActual + 1 < rota.length ? rota[indiceActual + 1] : null;

  /// O XP que fecha a etapa actual (em Pemba, o fim da viagem).
  int get _xpDaMeta => actual.xpParaChegar + RegrasViagem.xpPorEtapa;

  /// Pemba e mais uma etapa: todas as províncias conquistadas.
  bool get completa => xp >= rota.last.xpParaChegar + RegrasViagem.xpPorEtapa;

  /// Quanto falta para a cidade seguinte (ou para acabar a viagem).
  int get faltam => completa ? 0 : _xpDaMeta - xp;

  /// De 0 a 1: a barra da etapa actual.
  double get fraccao =>
      completa ? 1 : (xp - actual.xpParaChegar) / RegrasViagem.xpPorEtapa;

  /// Conquistada: já passou por ela (ou acabou a viagem).
  bool conquistada(int indice) => completa || indice < indiceActual;

  /// A frase da barra: «Faltam 80 XP para Chimoio».
  String get textoFalta {
    if (completa) return 'Viagem completa!';
    final destino = seguinte?.paraCidade ?? 'para acabar a viagem';
    return faltam == 1 ? 'Falta 1 XP $destino' : 'Faltam $faltam XP $destino';
  }

  /// Para o leitor de ecrã: «Estás na Beira, faltam 80 XP para Chimoio».
  String get descricao {
    if (completa) {
      return 'Viagem completa: chegaste ${actual.aCidade}, '
          'todas as províncias abertas';
    }
    final falta = textoFalta.replaceFirst('F', 'f');
    return 'Estás ${actual.naCidade}, $falta';
  }
}
