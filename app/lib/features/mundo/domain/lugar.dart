/// Os lugares da Volta ao mundo (`assets/data/mundo/lugares.json`): 18 em
/// Moçambique e 4 em cada continente, com fotografia, três factos e cinco
/// perguntas.
library;

/// Por onde passa a Volta ao mundo, por esta ordem.
enum Etapa {
  mocambique('Moçambique', 'mz_ilha.jpg'),
  africa('África', 'v_gize.jpg'),
  europa('Europa', 'v_roma.jpg'),
  asia('Ásia', 'v_fuji.jpg'),
  america('América', 'v_machu.jpg');

  const Etapa(this.nome, this._capa);

  final String nome;
  final String _capa;

  /// A fotografia do cartão do continente (Resto do mundo).
  String get capa => 'lugares/$_capa';

  /// Os separadores da lista de Moçambique, de sul para norte.
  static const zonasMocambique = ['Maputo', 'Sul', 'Centro', 'Norte'];

  /// Os continentes, sem Moçambique.
  static const mundo = [africa, europa, asia, america];

  static Etapa? deId(String? id) => values.asNameMap()[id];
}

/// Um facto da folha do lugar: «1898» e «Até este ano foi a capital.».
class Facto {
  const Facto({required this.destaque, required this.texto});

  factory Facto.fromJson(Map<String, Object?> json) => Facto(
    destaque: json['destaque']! as String,
    texto: json['texto']! as String,
  );

  final String destaque;
  final String texto;
}

/// Uma das cinco perguntas de um lugar, com a resposta e a dica. Só o
/// repositório a vê inteira: o ecrã recebe a pergunta sem a certa.
class PerguntaLugar {
  const PerguntaLugar({
    required this.pergunta,
    required this.opcoes,
    required this.certa,
    required this.dica,
  });

  factory PerguntaLugar.fromJson(Map<String, Object?> json) => PerguntaLugar(
    pergunta: json['pergunta']! as String,
    opcoes: (json['opcoes']! as List).cast<String>(),
    certa: json['certa']! as int,
    dica: json['dica']! as String,
  );

  final String pergunta;
  final List<String> opcoes;
  final int certa;
  final String dica;
}

class Lugar {
  const Lugar({
    required this.id,
    required this.nome,
    required this.etapa,
    required this.onde,
    required this.ordem,
    this.zona = '',
    required this.imagem,
    required this.credito,
    required this.factos,
    required this.perguntas,
    this.lat = 0,
    this.lon = 0,
    this.revisto = false,
  });

  factory Lugar.fromJson(Map<String, Object?> json) => Lugar(
    id: json['id']! as String,
    nome: json['nome']! as String,
    etapa: Etapa.deId(json['etapa'] as String?) ?? Etapa.mocambique,
    onde: json['onde']! as String,
    zona: json['zona'] as String? ?? '',
    ordem: json['ordem']! as int,
    lat: (json['lat']! as num).toDouble(),
    lon: (json['lon']! as num).toDouble(),
    imagem: json['imagem']! as String,
    credito: json['credito']! as String,
    factos: [
      for (final f in json['factos']! as List)
        Facto.fromJson(f as Map<String, Object?>),
    ],
    perguntas: [
      for (final p in json['perguntas']! as List)
        PerguntaLugar.fromJson(p as Map<String, Object?>),
    ],
    revisto: json['revisto'] as bool? ?? false,
  );

  final String id;
  final String nome;
  final Etapa etapa;

  /// A província (em Moçambique) ou o país: «Nampula», «Tanzânia».
  final String onde;

  /// O separador da lista de Moçambique: «Maputo», «Sul», «Centro» ou
  /// «Norte» (no mundo, o continente).
  final String zona;

  /// A ordem dentro da [etapa], a partir de 1.
  final int ordem;
  final double lat;
  final double lon;

  /// O ficheiro em `assets/img/lugares/`.
  final String imagem;

  /// O autor e a licença da fotografia: «Rosino, CC BY-SA 2.0».
  final String credito;
  final List<Facto> factos;
  final List<PerguntaLugar> perguntas;

  /// Se um professor já reviu os textos.
  final bool revisto;

  /// O caminho da fotografia para [Imagem].
  String get foto => 'lugares/$imagem';

  bool get emMocambique => etapa == Etapa.mocambique;

  /// O carimbo que este lugar dá: o da província, em Moçambique, ou o do
  /// país (o código da bandeira), no resto do mundo.
  String get carimbo =>
      emMocambique ? Carimbos.daProvincia(onde) : Carimbos.doPais(onde);

  /// O id estável da pergunta [indice] (0 a 4): `ilha-1`.
  String idPergunta(int indice) => '$id-${indice + 1}';
}

/// Os ids dos carimbos do passaporte.
abstract final class Carimbos {
  /// As 11 de Moçambique: as 10 províncias e a cidade de Maputo.
  static const provincias = [
    'Maputo Cidade',
    'Maputo Província',
    'Gaza',
    'Inhambane',
    'Sofala',
    'Manica',
    'Tete',
    'Zambézia',
    'Nampula',
    'Cabo Delgado',
    'Niassa',
  ];

  /// `mz:Nampula`.
  static String daProvincia(String provincia) => 'mz:$provincia';

  /// O contorno no mapa da província: Maputo Cidade e Maputo Província
  /// usam o mesmo («Maputo»).
  static String contorno(String provincia) =>
      provincia.startsWith('Maputo') ? 'Maputo' : provincia;

  /// O país de cada lugar do mundo, pelo código da bandeira.
  static const _paises = {
    'África do Sul': 'za',
    'Tanzânia': 'tz',
    'Egipto': 'eg',
    'Quénia': 'ke',
    'Itália': 'it',
    'França': 'fr',
    'Portugal': 'pt',
    'Inglaterra': 'gb',
    'Japão': 'jp',
    'China': 'cn',
    'Jordânia': 'jo',
    'Índia': 'in',
    'Peru': 'pe',
    'Brasil': 'br',
    'Estados Unidos': 'us',
    'México': 'mx',
  };

  /// O código do país (`tz`), que é também o carimbo do Duelo de bandeiras.
  static String doPais(String pais) =>
      _paises[pais] ?? pais.toLowerCase().replaceAll(' ', '-');

  /// O nome do país de um carimbo do mundo (`tz` → «Tanzânia»), se for um
  /// dos lugares.
  static String? nomeDoPais(String codigo) {
    for (final MapEntry(:key, :value) in _paises.entries) {
      if (value == codigo) return key;
    }
    return null;
  }

  /// Os códigos dos países dos lugares do mundo.
  static Iterable<String> get paisesDosLugares => _paises.values;

  /// «de Nampula», «da Zambézia», «do Niassa», «dos Estados Unidos».
  static String comDe(String nome) => '${_de[nome] ?? 'de'} $nome';

  static const _de = {
    'Zambézia': 'da',
    'Niassa': 'do',
    'África do Sul': 'da',
    'Tanzânia': 'da',
    'Egipto': 'do',
    'Quénia': 'do',
    'Itália': 'da',
    'França': 'da',
    'Inglaterra': 'da',
    'Japão': 'do',
    'China': 'da',
    'Jordânia': 'da',
    'Índia': 'da',
    'Peru': 'do',
    'Brasil': 'do',
    'Estados Unidos': 'dos',
    'México': 'do',
  };

  static bool deMocambique(String carimbo) => carimbo.startsWith('mz:');

  /// `mz:Nampula` → «Nampula».
  static String provinciaDe(String carimbo) => carimbo.substring(3);
}
