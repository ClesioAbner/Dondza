import '../../../core/nivel_trilha.dart';
import '../domain/disciplina.dart';

/// O banco de perguntas como está nos ficheiros, com as respostas certas.
/// Só o repositório o lê: os ecrãs recebem `PerguntaQuiz`, sem a chave.
class BancoQuiz {
  const BancoQuiz({
    required this.disciplinas,
    required this.paises,
    required this.mapas,
    required this.monumentos,
    required this.distractores,
  });

  /// As 12 disciplinas, de `dondza-fluxo/dados/banco_perguntas.json`.
  static const ficheiroDisciplinas = 'assets/data/quiz/disciplinas.json';

  /// Os países, mapas e monumentos dos jogos de Geografia.
  static const ficheiroGeografia = 'assets/data/quiz/geografia.json';

  factory BancoQuiz.fromJson({
    required Map<String, Object?> disciplinas,
    required Map<String, Object?> geografia,
  }) {
    List<Map<String, Object?>> lista(Map<String, Object?> json, String campo) =>
        (json[campo] as List).cast<Map<String, Object?>>();
    return BancoQuiz(
      disciplinas: [
        for (final d in lista(disciplinas, 'disciplinas'))
          DisciplinaBanco.fromJson(d),
      ],
      paises: [for (final p in lista(geografia, 'paises')) Pais.fromJson(p)],
      mapas: [
        for (final m in lista(geografia, 'mapas')) ImagemPais.fromJson(m),
      ],
      monumentos: [
        for (final m in lista(geografia, 'monumentos')) ImagemPais.fromJson(m),
      ],
      distractores: (geografia['distractores'] as List).cast<String>(),
    );
  }

  final List<DisciplinaBanco> disciplinas;
  final List<Pais> paises;
  final List<ImagemPais> mapas;
  final List<ImagemPais> monumentos;

  /// Países que servem de opção errada nos mapas e monumentos.
  final List<String> distractores;

  DisciplinaBanco disciplina(String id) => disciplinas.firstWhere(
    (d) => d.disciplina.id == id,
    orElse: () => throw ArgumentError.value(id, 'id', 'Disciplina não existe'),
  );
}

class DisciplinaBanco {
  const DisciplinaBanco({required this.disciplina, required this.perguntas});

  factory DisciplinaBanco.fromJson(Map<String, Object?> json) {
    final perguntas = [
      for (final p in (json['perguntas'] as List).cast<Map<String, Object?>>())
        PerguntaBanco.fromJson(p),
    ];
    return DisciplinaBanco(
      disciplina: Disciplina(
        id: json['id'] as String,
        nome: json['nome'] as String,
        imagem: json['imagem'] as String,
        temas: json['temas'] as String,
        porNivel: {
          for (final nivel in NivelTrilha.values)
            nivel: perguntas.where((p) => p.nivel == nivel).length,
        },
      ),
      perguntas: perguntas,
    );
  }

  final Disciplina disciplina;
  final List<PerguntaBanco> perguntas;
}

class PerguntaBanco {
  const PerguntaBanco({
    required this.id,
    required this.nivel,
    required this.enunciado,
    required this.certa,
    required this.erradas,
    required this.revisto,
    this.explicacao,
  });

  factory PerguntaBanco.fromJson(Map<String, Object?> json) => PerguntaBanco(
    id: json['id'] as String,
    nivel: NivelTrilha.values.byName(json['nivel'] as String),
    enunciado: json['enunciado'] as String,
    certa: json['certa'] as String,
    erradas: (json['erradas'] as List).cast<String>(),
    revisto: json['revisto'] as bool? ?? false,
    explicacao: json['explicacao'] as String?,
  );

  final String id;
  final NivelTrilha nivel;
  final String enunciado;
  final String certa;
  final List<String> erradas;
  final bool revisto;

  /// Porque a certa está certa (1 a 2 frases). Mostra-se só depois de
  /// responder errado, como a chave.
  final String? explicacao;
}

/// Um país com a sua bandeira (flag-icons, MIT).
class Pais {
  const Pais({required this.codigo, required this.nome});

  factory Pais.fromJson(Map<String, Object?> json) =>
      Pais(codigo: json['codigo'] as String, nome: json['nome'] as String);

  final String codigo;
  final String nome;

  String get bandeira => 'fl_$codigo.svg';
}

/// Um mapa ou monumento e o país a que pertence.
class ImagemPais {
  const ImagemPais({required this.imagem, required this.nome});

  factory ImagemPais.fromJson(Map<String, Object?> json) => ImagemPais(
    imagem: json['imagem'] as String,
    nome: json['nome'] as String,
  );

  final String imagem;
  final String nome;
}
