/// A viagem do Progresso: de Maputo a Pemba, uma província por cada 3
/// passos passados, somados em todas as disciplinas (design → 5-progresso).
library;

/// As regras da viagem, num só sítio.
abstract final class RegrasViagem {
  /// Os passos que abrem cada província (`passos_para_chegar` do mapa).
  static const passosPorEtapa = 3;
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

  /// Os passos com que se chega aqui: Maputo logo, depois uma etapa por
  /// cidade.
  int get passosParaChegar => (ordem - 1) * RegrasViagem.passosPorEtapa;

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

/// Onde vai a viagem com [passos] passados. A paragem actual é a última a
/// que os passos já chegam; depois de Pemba e de mais uma etapa, a viagem
/// fica completa. Repetir um passo já passado não conta outra vez: os
/// passos vêm dos caminhos, onde cada um só passa uma vez.
class Viagem {
  Viagem({required int passos, this.rota = rotaMocambique})
    : assert(rota.isNotEmpty, 'A viagem precisa de paragens.'),
      passos = passos < 0 ? 0 : passos;

  /// Pela ordem: Maputo primeiro.
  final List<Paragem> rota;
  final int passos;

  /// Ainda sem passos: «Partir».
  bool get porComecar => passos == 0;

  /// O índice da paragem actual em [rota].
  int get indiceActual {
    var indice = 0;
    for (final (i, paragem) in rota.indexed) {
      if (paragem.passosParaChegar <= passos) indice = i;
    }
    return indice;
  }

  Paragem get actual => rota[indiceActual];

  /// A próxima cidade, ou `null` em Pemba.
  Paragem? get seguinte =>
      indiceActual + 1 < rota.length ? rota[indiceActual + 1] : null;

  /// Os passos que fecham a etapa actual (em Pemba, o fim da viagem).
  int get _meta => actual.passosParaChegar + RegrasViagem.passosPorEtapa;

  /// Pemba e mais uma etapa: todas as províncias conquistadas.
  bool get completa =>
      passos >= rota.last.passosParaChegar + RegrasViagem.passosPorEtapa;

  /// Quanto falta para a cidade seguinte (ou para acabar a viagem).
  int get faltam => completa ? 0 : _meta - passos;

  /// De 0 a 1: a barra da etapa actual.
  double get fraccao => completa
      ? 1
      : (passos - actual.passosParaChegar) / RegrasViagem.passosPorEtapa;

  /// Conquistada: já passou por ela (ou acabou a viagem).
  bool conquistada(int indice) => completa || indice < indiceActual;

  /// A frase da barra: «Faltam 2 passos para Chimoio».
  String get textoFalta {
    if (completa) return 'Viagem completa!';
    final destino = seguinte?.paraCidade ?? 'para acabar a viagem';
    return faltam == 1
        ? 'Falta 1 passo $destino'
        : 'Faltam $faltam passos $destino';
  }

  /// Para o leitor de ecrã: «Estás na Beira, faltam 2 passos para Chimoio».
  String get descricao {
    if (completa) {
      return 'Viagem completa: chegaste ${actual.aCidade}, '
          'todas as províncias abertas';
    }
    final falta = textoFalta.replaceFirst('F', 'f');
    return 'Estás ${actual.naCidade}, $falta';
  }
}
