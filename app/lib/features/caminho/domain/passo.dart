/// Os passos de uma disciplina (`assets/data/passos/<disciplina>.json`).
///
/// Cada disciplina tem 3 níveis com 5 passos cada. Cada passo tem um
/// quadro (Percebe), um aquecimento (Experimenta) e as perguntas da Marra.
/// Por agora só o Iniciante está escrito.
library;

import 'dart:math';

import '../../../core/nivel_trilha.dart';
import '../../aprender/domain/aquecimento.dart';

/// As regras de passar, num só sítio (`regras.json`). Podem mudar.
class RegrasPassos {
  const RegrasPassos({
    this.perguntasPorPasso = 10,
    this.certasParaPassar = 7,
    this.passosPorNivel = 5,
    this.passosPorProvincia = 3,
    this.soRevistas = false,
  });

  factory RegrasPassos.fromJson(
    Map<String, Object?> json, {
    bool soRevistas = false,
  }) => RegrasPassos(
    perguntasPorPasso: json['perguntas_por_passo'] as int? ?? 10,
    certasParaPassar: json['certas_para_passar'] as int? ?? 7,
    passosPorNivel: json['passos_por_nivel'] as int? ?? 5,
    passosPorProvincia: json['passos_por_provincia'] as int? ?? 3,
    soRevistas: soRevistas,
  );

  /// As perguntas de cada Marra.
  final int perguntasPorPasso;

  /// Quantas certas (na primeira resposta) passam o passo.
  final int certasParaPassar;
  final int passosPorNivel;

  /// Quantos passos passados andam uma província no Progresso.
  final int passosPorProvincia;

  /// Na versão para a loja só entram as perguntas revistas por um
  /// professor; em desenvolvimento entram todas.
  final bool soRevistas;

  bool passou(int certas) => certas >= certasParaPassar;
}

/// Uma linha do quadro escrito a giz (`quadro_linhas`).
class LinhaQuadro {
  const LinhaQuadro({
    this.texto = '',
    this.grande = true,
    this.destaque,
    this.separador = false,
  });

  factory LinhaQuadro.fromJson(Map<String, Object?> json) => LinhaQuadro(
    texto: json['texto'] as String? ?? '',
    grande: json['tamanho'] != 'pequeno',
    destaque: json['destaque'] as String?,
    separador: json['separador'] == true,
  );

  final String texto;

  /// `grande`: branco, peso 800; `pequeno`: verde-claro, peso 600.
  final bool grande;

  /// O pedaço do [texto] pintado a laranja-claro.
  final String? destaque;

  /// Um traço tracejado, sem texto.
  final bool separador;
}

/// Uma pergunta da Marra, com a resposta certa (só o repositório a vê).
class PerguntaPasso {
  const PerguntaPasso({
    required this.id,
    required this.pergunta,
    required this.opcoes,
    required this.certa,
    required this.explicacao,
    required this.dificuldade,
    required this.revisto,
  });

  factory PerguntaPasso.fromJson(Map<String, Object?> json, String id) =>
      PerguntaPasso(
        id: id,
        pergunta: json['pergunta']! as String,
        opcoes: (json['opcoes']! as List).cast<String>(),
        certa: json['certa']! as int,
        explicacao: json['explicacao'] as String? ?? '',
        dificuldade: (json['dificuldade'] as int? ?? 2).clamp(1, 3),
        revisto: json['revisto'] == true,
      );

  /// Estável: a disciplina, o nível, o passo e a posição
  /// (`ingles-ini-1-03`).
  final String id;
  final String pergunta;
  final List<String> opcoes;

  /// A posição da certa em [opcoes].
  final int certa;
  final String explicacao;

  /// 1 fácil, 2 média, 3 difícil.
  final int dificuldade;

  /// Se um professor já a viu.
  final bool revisto;
}

/// Um passo de um nível.
class Passo {
  const Passo({
    required this.nivel,
    required this.numero,
    required this.assunto,
    required this.dondo,
    required this.fala,
    required this.perguntas,
    this.quadro,
    this.descricaoQuadro,
    this.linhasQuadro = const [],
    this.aquecimento,
    this.visual,
  });

  factory Passo.fromJson(Map<String, Object?> json, String disciplina) {
    final nivel = NivelTrilha.deTexto(json['nivel']! as String);
    final numero = json['passo']! as int;
    final perguntas = (json['perguntas'] as List? ?? const [])
        .cast<Map<String, Object?>>();
    final prefixo = '$disciplina-${nivel.name.substring(0, 3)}-$numero';
    return Passo(
      nivel: nivel,
      numero: numero,
      assunto: json['assunto']! as String,
      dondo: json['dondo'] as String? ?? 'boa',
      fala: json['fala'] as String? ?? '',
      perguntas: [
        for (final (i, p) in perguntas.indexed)
          PerguntaPasso.fromJson(
            p,
            '$prefixo-${(i + 1).toString().padLeft(2, '0')}',
          ),
      ],
      quadro: json['quadro'] as String?,
      descricaoQuadro: json['descricao_do_quadro'] as String?,
      linhasQuadro: [
        for (final linha in (json['quadro_linhas'] as List? ?? const []))
          LinhaQuadro.fromJson(linha as Map<String, Object?>),
      ],
      aquecimento: switch (json['experimenta']) {
        final Map<String, Object?> a => Aquecimento.deJson(a),
        _ => null,
      },
      visual: json['visual'] as String?,
    );
  }

  final NivelTrilha nivel;

  /// De 1 a 5, pela ordem do ficheiro: do mais simples ao mais complexo.
  final int numero;

  /// O nome ao lado da bolinha no caminho («O verbo «to be»»).
  final String assunto;

  /// A pose do Dondo ao lado do quadro (`ola`, `boa`…).
  final String dondo;

  /// O que o Dondo diz no balão.
  final String fala;
  final List<PerguntaPasso> perguntas;

  /// A imagem do quadro (`quadro_ingles.png`), ou `null` se o quadro é
  /// escrito a giz ([linhasQuadro]).
  final String? quadro;
  final String? descricaoQuadro;
  final List<LinhaQuadro> linhasQuadro;
  final Aquecimento? aquecimento;

  /// O desenho do Experimenta (`balao`, `planta`…); `null` é o papel
  /// quadriculado.
  final String? visual;

  /// As perguntas que se podem mostrar com estas [regras].
  List<PerguntaPasso> visiveis(RegrasPassos regras) => regras.soRevistas
      ? [
          for (final p in perguntas)
            if (p.revisto) p,
        ]
      : perguntas;

  /// Um passo com menos perguntas do que uma Marra não abre («Em breve»).
  /// Nunca se repetem perguntas para encher.
  bool pronto(RegrasPassos regras) =>
      visiveis(regras).length >= regras.perguntasPorPasso;
}

/// Os passos escritos de uma disciplina.
class ConteudoDisciplina {
  const ConteudoDisciplina({required this.disciplina, required this.passos});

  factory ConteudoDisciplina.fromJson(Map<String, Object?> json) {
    final disciplina = json['disciplina']! as String;
    return ConteudoDisciplina(
      disciplina: disciplina,
      passos: [
        for (final p in (json['passos'] as List? ?? const []))
          Passo.fromJson(p as Map<String, Object?>, disciplina),
      ]..sort((a, b) => a.numero.compareTo(b.numero)),
    );
  }

  /// O id do ficheiro (`ingles`).
  final String disciplina;
  final List<Passo> passos;

  /// Os passos de [nivel], por ordem.
  List<Passo> doNivel(NivelTrilha nivel) => [
    for (final p in passos)
      if (p.nivel == nivel) p,
  ];

  /// O passo [numero] (1–5) de [nivel], se está escrito.
  Passo? passo(NivelTrilha nivel, int numero) {
    for (final p in passos) {
      if (p.nivel == nivel && p.numero == numero) return p;
    }
    return null;
  }

  /// Se o [nivel] tem os passos todos escritos e prontos; senão diz-se
  /// «Médio em breve».
  bool escrito(NivelTrilha nivel, RegrasPassos regras) {
    final passos = doNivel(nivel);
    return passos.length >= regras.passosPorNivel &&
        passos.every((p) => p.pronto(regras));
  }
}

/// As perguntas de uma Marra (secção 17): 3 fáceis, 4 médias e 3 difíceis
/// (em 10), por esta ordem. Sorteia só dentro de cada grupo. Se um grupo
/// não chega, completa com o vizinho, sem sair da ordem da dificuldade.
/// Nunca repete perguntas: com menos de [quantas], vão as que há.
List<PerguntaPasso> escolherMarra(
  List<PerguntaPasso> perguntas,
  int quantas,
  Random sorte,
) {
  final grupos = {
    for (var d = 1; d <= 3; d++)
      d: [
        for (final p in perguntas)
          if (p.dificuldade == d) p,
      ]..shuffle(sorte),
  };
  final pontas = (quantas * 3 / 10).round();
  final quer = {1: pontas, 2: quantas - 2 * pontas, 3: pontas};
  final tira = {
    for (final d in grupos.keys) d: min(quer[d]!, grupos[d]!.length),
  };
  // Os vizinhos de cada grupo, do mais perto para o mais longe.
  const vizinhos = {
    1: [2, 3],
    2: [1, 3],
    3: [2, 1],
  };
  for (var d = 1; d <= 3; d++) {
    var falta = quer[d]! - tira[d]!;
    for (final v in vizinhos[d]!) {
      if (falta <= 0) break;
      final mais = min(falta, grupos[v]!.length - tira[v]!);
      tira[v] = tira[v]! + mais;
      falta -= mais;
    }
  }
  return [for (var d = 1; d <= 3; d++) ...grupos[d]!.take(tira[d]!)];
}

/// A última Marra de um passo: as perguntas que vieram e as que falhou na
/// primeira resposta. Serve para repetir («Voltam as 5 que falhaste…»).
class TentativaPasso {
  const TentativaPasso({this.vistas = const [], this.falhadas = const {}});

  factory TentativaPasso.fromJson(Map<String, Object?> json) => TentativaPasso(
    vistas: (json['vistas'] as List? ?? const []).cast<String>(),
    falhadas: {...(json['falhadas'] as List? ?? const []).cast<String>()},
  );

  /// Os ids das perguntas, pela ordem em que vieram.
  final List<String> vistas;
  final Set<String> falhadas;

  Map<String, Object?> toJson() => {
    'vistas': vistas,
    'falhadas': [...falhadas]..sort(),
  };

  @override
  bool operator ==(Object other) =>
      other is TentativaPasso &&
      _mesmaLista(other.vistas, vistas) &&
      other.falhadas.length == falhadas.length &&
      other.falhadas.containsAll(falhadas);

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(vistas), Object.hashAllUnordered(falhadas));

  static bool _mesmaLista(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// Uma Marra repetida: as perguntas e de onde vêm.
typedef RepeticaoMarra = ({
  List<PerguntaPasso> perguntas,
  int falhadas,
  int novas,
  int certas,
});

/// Repetir um passo (secção 14): primeiro as que falhou, depois perguntas
/// novas do passo até fazer [quantas]; se não chegam, as que acertou.
/// Tudo da mais fácil para a mais difícil. Nunca repete perguntas.
RepeticaoMarra repetirMarra(
  List<PerguntaPasso> perguntas,
  int quantas,
  TentativaPasso anterior,
  Random sorte,
) {
  final vistas = anterior.vistas.toSet();
  final falhadas = [
    for (final p in perguntas)
      if (anterior.falhadas.contains(p.id)) p,
  ].take(quantas).toList();
  final novas = [
    for (final p in perguntas)
      if (!vistas.contains(p.id)) p,
  ]..shuffle(sorte);
  final certas = [
    for (final p in perguntas)
      if (vistas.contains(p.id) && !anterior.falhadas.contains(p.id)) p,
  ]..shuffle(sorte);
  final tiraNovas = min(quantas - falhadas.length, novas.length);
  final tiraCertas = min(quantas - falhadas.length - tiraNovas, certas.length);
  final todas = [
    ...falhadas,
    ...novas.take(tiraNovas),
    ...certas.take(tiraCertas),
  ];
  // Ordem estável: dentro da mesma dificuldade, fica a ordem de cima.
  final ordenadas = [
    for (var d = 1; d <= 3; d++)
      for (final p in todas)
        if (p.dificuldade == d) p,
  ];
  return (
    perguntas: ordenadas,
    falhadas: falhadas.length,
    novas: tiraNovas,
    certas: tiraCertas,
  );
}
