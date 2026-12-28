import '../../../core/nivel_trilha.dart';

/// Uma das 12 disciplinas (ecrãs Outras e D_xxx).
class Disciplina {
  const Disciplina({
    required this.id,
    required this.nome,
    required this.imagem,
    required this.temas,
    required this.porNivel,
  });

  /// As 3 letras do fluxo (`mat`, `his`, `geo`…), também nos ids das
  /// perguntas e nas rotas.
  final String id;
  final String nome;

  /// Ficheiro em `assets/img/` (PNG ou SVG).
  final String imagem;

  /// Linha dos temas no D_xxx (ex.: «Luta de libertação, independência»).
  final String temas;

  /// Quantas perguntas há em cada nível.
  final Map<NivelTrilha, int> porNivel;

  /// O id de cada disciplina nos dados e nas imagens da actualização do
  /// fluxo (`actualizacao-fluxo/dados/disciplinas.json`, `disc_matematica`).
  static const idsFluxo = {
    'mat': 'matematica',
    'por': 'portugues',
    'ing': 'ingles',
    'fis': 'fisica',
    'qui': 'quimica',
    'inf': 'informatica',
    'geo': 'geografia',
    'his': 'historia_mocambique',
    'hmu': 'historia_universal',
    'ger': 'cultura_geral',
    'art': 'artistas_mocambique',
    'jog': 'jogos_tradicoes',
  };

  /// `matematica` para `mat`.
  String get idFluxo => idsFluxo[id] ?? id;

  /// A imagem 3D da disciplina nos cadernos (`disciplinas/disc_matematica.png`).
  String get capa => 'disciplinas/disc_$idFluxo.png';

  /// A disciplina de Geografia tem um menu próprio (D_geo).
  static const geografia = 'geo';

  /// Cada ronda sorteia até 10 perguntas (regras do fluxo).
  static const perguntasPorRonda = 10;

  /// Cada lição do Caminho tem até 5 perguntas do seu nível (Pergunta:
  /// «3/5»).
  static const perguntasPorLicao = 5;

  int get total => porNivel.values.fold(0, (soma, n) => soma + n);

  int get perguntasNaRonda =>
      total < perguntasPorRonda ? total : perguntasPorRonda;

  /// «16 perguntas, de Iniciante a Difícil».
  String get resumo {
    final niveis = [
      for (final nivel in NivelTrilha.values)
        if ((porNivel[nivel] ?? 0) > 0) nivel,
    ];
    final texto = '$total ${total == 1 ? 'pergunta' : 'perguntas'}';
    if (niveis.length < 2) return texto;
    return '$texto, de ${niveis.first.label} a ${niveis.last.label}';
  }
}

/// Os números do menu de Geografia (D_geo).
class ResumoGeografia {
  const ResumoGeografia({required this.paises, required this.perguntas});

  /// Bandeiras que o «Que bandeira é?» pode mostrar.
  final int paises;

  /// Perguntas de «Capitais, rios e montanhas».
  final int perguntas;
}
