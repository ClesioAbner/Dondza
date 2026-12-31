/// Os lugares e as zonas da Volta ao mundo (`assets/data/mundo/lugares.json`):
/// 18 lugares em Moçambique e 4 em cada continente, com fotografia, três
/// factos e seis perguntas com imagem; 8 zonas, um carimbo cada.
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

/// Uma das 8 zonas da Volta ao mundo (`lugares.json → zonas`): Maputo,
/// Sul, Centro, Norte, África, Europa, Ásia e América. Cada uma dá um
/// carimbo, quando todas as perguntas de todos os lugares dela estão
/// certas.
class Zona {
  const Zona({
    required this.id,
    required this.nome,
    required this.emMocambique,
    required this.ordem,
    required this.lugares,
    required this.perguntas,
  });

  factory Zona.fromJson(Map<String, Object?> json) => Zona(
    id: json['id']! as String,
    nome: json['nome']! as String,
    emMocambique: json['seccao'] == 'mocambique',
    ordem: json['ordem']! as int,
    lugares: (json['lugares']! as List).cast<String>(),
    perguntas: json['perguntas']! as int,
  );

  /// `maputo`, `africa`…
  final String id;

  /// «Maputo», «África»: o nome do separador e do carimbo.
  final String nome;

  /// As quatro de Moçambique; as outras são o resto do mundo.
  final bool emMocambique;
  final int ordem;

  /// Os ids dos lugares, pela ordem da viagem.
  final List<String> lugares;

  /// As perguntas da zona, como diz o ficheiro (o carimbo conta-as dos
  /// lugares; um teste confirma que batem certo).
  final int perguntas;

  /// «o Sul», «a Europa», «Maputo»: para «Agora o Sul: …».
  String get comArtigo => switch (id) {
    'maputo' => nome,
    'sul' || 'centro' || 'norte' => 'o $nome',
    _ => 'a $nome',
  };

  /// «de Maputo», «do Sul», «da Europa»: para «o carimbo de …».
  String get comDe => switch (id) {
    'maputo' || 'africa' => 'de $nome',
    'sul' || 'centro' || 'norte' => 'do $nome',
    _ => 'da $nome',
  };

  /// O nome de baixo do carimbo.
  String get baixo => emMocambique ? 'Moçambique' : 'Volta ao mundo';
}

/// O que se faz numa pergunta de um lugar: o ecrã de `3-pergunta-…`.
enum TipoPerguntaLugar {
  /// Só um bocado da fotografia; ao acertar, afasta até se ver tudo.
  perto,

  /// Quatro fotografias: toca na certa.
  escolhe,

  /// Duas fotografias com nome: «Qual é a mais antiga?».
  compara,

  /// Uma fotografia e quatro respostas.
  facto,

  /// O mapa de Moçambique: toca na província.
  mapa,

  /// Quatro bandeiras com o nome do país.
  bandeira;

  static TipoPerguntaLugar deId(String? id) =>
      values.asNameMap()[id] ?? TipoPerguntaLugar.facto;
}

/// Uma imagem de uma pergunta: o ficheiro e o sítio que fica ao centro
/// quando se corta ([x] e [y], de 0 a 100). As fotografias já vêm no
/// tamanho certo: enchem o espaço, nunca se ampliam (o `zoom` do JSON é
/// sempre 1 e não se lê).
class ImagemPergunta {
  const ImagemPergunta({
    required this.ficheiro,
    this.x = 50,
    this.y = 50,
    this.credito = '',
    this.nome,
    this.faltaPropria = false,
  });

  factory ImagemPergunta.fromJson(Map<String, Object?> json) => ImagemPergunta(
    ficheiro: json['ficheiro']! as String,
    x: (json['x'] as num? ?? 50).toDouble(),
    y: (json['y'] as num? ?? 50).toDouble(),
    credito: json['credito'] as String? ?? '',
    nome: json['nome'] as String?,
    faltaPropria: json['falta_propria'] as bool? ?? false,
  );

  final String ficheiro;
  final double x;
  final double y;
  final String credito;

  /// O nome escrito na fotografia (`compara`): «Casa de Ferro».
  final String? nome;

  /// Ainda usa a fotografia do lugar: vem uma só para esta pergunta.
  final bool faltaPropria;

  /// O caminho para [Imagem].
  String get foto => 'lugares/$ficheiro';
}

/// Uma bandeira das respostas: o código (`za`) e o país.
typedef BandeiraResposta = ({String codigo, String pais});

/// Uma das seis perguntas de um lugar. Só o repositório a vê inteira: com
/// servidor, a certa chega depois de responder.
class PerguntaLugar {
  const PerguntaLugar({
    required this.id,
    required this.tipo,
    required this.pergunta,
    this.imagem,
    this.imagens = const [],
    this.opcoes = const [],
    this.bandeiras = const [],
    this.certa = 0,
    this.provincia,
    required this.dica,
    this.sabias,
    this.imagemCerta,
  });

  factory PerguntaLugar.fromJson(Map<String, Object?> json) {
    final certa = json['certa'];
    return PerguntaLugar(
      id: json['id']! as String,
      tipo: TipoPerguntaLugar.deId(json['tipo'] as String?),
      pergunta: json['pergunta']! as String,
      imagem: switch (json['imagem']) {
        final Map<String, Object?> imagem => ImagemPergunta.fromJson(imagem),
        _ => null,
      },
      imagens: [
        for (final i in json['imagens'] as List? ?? const [])
          ImagemPergunta.fromJson(i as Map<String, Object?>),
      ],
      opcoes: (json['opcoes'] as List? ?? const []).cast<String>(),
      bandeiras: [
        for (final b in json['bandeiras'] as List? ?? const [])
          (
            codigo: (b as Map<String, Object?>)['codigo']! as String,
            pais: b['pais']! as String,
          ),
      ],
      certa: certa is int ? certa : 0,
      provincia: certa is String ? certa : null,
      dica: json['dica'] as String? ?? '',
      sabias: json['sabias'] as String?,
      imagemCerta: switch (json['imagemCerta']) {
        final Map<String, Object?> imagem => ImagemPergunta.fromJson(imagem),
        _ => null,
      },
    );
  }

  /// `ponte-1`: estável, para guardar as certas.
  final String id;
  final TipoPerguntaLugar tipo;
  final String pergunta;

  /// A fotografia (`perto`, `facto`, `bandeira`, e a pequena do `mapa`).
  final ImagemPergunta? imagem;

  /// As fotografias a escolher (`escolhe`: 4; `compara`: 2).
  final List<ImagemPergunta> imagens;

  /// As respostas escritas (`perto`, `facto`).
  final List<String> opcoes;

  /// As bandeiras a escolher (`bandeira`).
  final List<BandeiraResposta> bandeiras;

  /// A posição da certa nas [opcoes], [imagens] ou [bandeiras].
  final int certa;

  /// No `mapa`, a província certa, como no contorno do mapa («Maputo»).
  final String? provincia;
  final String dica;

  /// «Sabias?» depois de acertar; `null`, fica só «Certa.».
  final String? sabias;

  /// Nas `perto`, a fotografia do lugar, que aparece ao acertar.
  final ImagemPergunta? imagemCerta;

  bool get noMapa => tipo == TipoPerguntaLugar.mapa;

  /// Quantas respostas há para escolher (no mapa, as províncias).
  int get numeroRespostas => switch (tipo) {
    TipoPerguntaLugar.escolhe || TipoPerguntaLugar.compara => imagens.length,
    TipoPerguntaLugar.bandeira => bandeiras.length,
    TipoPerguntaLugar.mapa => 0,
    _ => opcoes.length,
  };

  /// O nome da resposta [i]: o texto, o país, o nome da fotografia ou «a
  /// fotografia C».
  String nomeDa(int i) => switch (tipo) {
    TipoPerguntaLugar.bandeira => bandeiras[i].pais,
    TipoPerguntaLugar.escolhe ||
    TipoPerguntaLugar.compara => imagens[i].nome ?? 'a fotografia ${letra(i)}',
    _ => opcoes[i],
  };

  /// A certa, para o «Era …» de quem falhou.
  String get nomeDaCerta => noMapa ? provincia ?? '' : nomeDa(certa);

  /// «A», «B»…
  static String letra(int i) => String.fromCharCode(65 + i);

  /// A mesma pergunta com as respostas noutra ordem (a certa segue a sua).
  /// [ordem] diz, para cada lugar novo, qual era a resposta antiga.
  PerguntaLugar baralhada(List<int> ordem) {
    List<T> por<T>(List<T> lista) => lista.length == ordem.length
        ? [for (final i in ordem) lista[i]]
        : lista;
    return PerguntaLugar(
      id: id,
      tipo: tipo,
      pergunta: pergunta,
      imagem: imagem,
      imagens: por(imagens),
      opcoes: por(opcoes),
      bandeiras: por(bandeiras),
      certa: noMapa ? certa : ordem.indexOf(certa),
      provincia: provincia,
      dica: dica,
      sabias: sabias,
      imagemCerta: imagemCerta,
    );
  }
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

  /// O nome da zona: «Maputo», «Sul», …, «África».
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

  /// O crédito só se escreve quando a licença o pede (CC BY e CC BY-SA);
  /// Magnific, CC0 e domínio público ficam em Definições.
  bool get mostraCredito => pedeCredito(credito);

  /// O contorno do mapa da província deste lugar («Maputo» junta a
  /// cidade e a província); `null` fora de Moçambique.
  String? get contorno => emMocambique ? Carimbos.contorno(onde) : null;
}

/// Se a licença de [credito] obriga a escrever o autor: CC BY e CC BY-SA.
bool pedeCredito(String credito) => credito.contains('CC BY');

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
