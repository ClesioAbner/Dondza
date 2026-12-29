/// O Caminho de uma disciplina (T1–T3): 3 níveis, cada um com 5 lições e
/// o exame do nível (o ★). Fazer o nó em curso avança um passo; fazer o
/// exame passa ao nível seguinte (Subiu).
library;

import '../../../core/nivel_trilha.dart';

abstract final class RegrasCaminho {
  /// Os nós 1 a 5 de cada nível.
  static const licoesPorNivel = 5;

  /// O ★ vem depois das lições.
  static const exame = licoesPorNivel;

  /// Lições e exame: os 6 nós do mapa.
  static const nos = licoesPorNivel + 1;

  /// Resultado: «4/5 certas» dá «+40 XP».
  static const xpPorCerta = 10;
}

/// Como se desenha um nó do mapa.
enum EstadoNo {
  /// Verde com o ✓.
  feito,

  /// Laranja, a pulsar, com a mascote em cima.
  atual,

  /// Cinzento: ainda não se chega lá.
  bloqueado,
}

/// Como se desenha um nível nas abas do topo.
enum EstadoNivel {
  /// Com o ✓ verde.
  concluido,

  /// O nível em curso.
  atual,

  /// Com o cadeado.
  bloqueado,
}

/// Os números de um nível, para o Subiu («5/5 lições», «200 XP», «80 %»).
class ResumoNivel {
  const ResumoNivel({
    this.licoes = 0,
    this.xp = 0,
    this.certas = 0,
    this.respondidas = 0,
  });

  factory ResumoNivel.fromJson(Map<String, Object?> json) => ResumoNivel(
    licoes: json['licoes'] as int? ?? 0,
    xp: json['xp'] as int? ?? 0,
    certas: json['certas'] as int? ?? 0,
    respondidas: json['respondidas'] as int? ?? 0,
  );

  final int licoes;
  final int xp;
  final int certas;
  final int respondidas;

  /// De 0 a 100.
  int get percentagem =>
      respondidas == 0 ? 0 : (certas * 100 / respondidas).round();

  ResumoNivel mais(ResultadoLicao resultado) => ResumoNivel(
    licoes: resultado.exame ? licoes : licoes + 1,
    xp: xp + resultado.xp,
    certas: certas + resultado.certas,
    respondidas: respondidas + resultado.total,
  );

  Map<String, Object?> toJson() => {
    'licoes': licoes,
    'xp': xp,
    'certas': certas,
    'respondidas': respondidas,
  };
}

/// Como correu uma lição (Resultado: «4/5 certas», «+40 XP», «1:52»).
class ResultadoLicao {
  const ResultadoLicao({
    required this.no,
    required this.certas,
    required this.total,
    required this.tempo,
  });

  /// O nó jogado: 0–4 as lições, [RegrasCaminho.exame] o exame.
  final int no;
  final int certas;
  final int total;
  final Duration tempo;

  bool get exame => no == RegrasCaminho.exame;
  int get xp => certas * RegrasCaminho.xpPorCerta;

  /// «1:52».
  String get textoTempo {
    final segundos = tempo.inSeconds;
    return '${segundos ~/ 60}:${(segundos % 60).toString().padLeft(2, '0')}';
  }
}

/// Até onde o aluno chegou no Caminho de uma disciplina.
class ProgressoCaminho {
  const ProgressoCaminho({
    this.nivel = NivelTrilha.iniciante,
    this.passo = 0,
    this.resumos = const {},
  });

  factory ProgressoCaminho.fromJson(Map<String, Object?> json) {
    final resumos = json['resumos'] as Map<String, Object?>? ?? const {};
    return ProgressoCaminho(
      nivel: NivelTrilha.values.byName(json['nivel']! as String),
      passo: (json['passo']! as int).clamp(0, RegrasCaminho.nos),
      resumos: {
        for (final MapEntry(:key, :value) in resumos.entries)
          NivelTrilha.values.byName(key): ResumoNivel.fromJson(
            value! as Map<String, Object?>,
          ),
      },
    );
  }

  /// O nível em curso.
  final NivelTrilha nivel;

  /// O nó em curso no [nivel]: 0–4 as lições, 5 o exame. Depois do exame
  /// do Difícil fica em [RegrasCaminho.nos]: o caminho está acabado.
  final int passo;

  final Map<NivelTrilha, ResumoNivel> resumos;

  bool get terminado => passo >= RegrasCaminho.nos;

  ResumoNivel resumo(NivelTrilha nivel) =>
      resumos[nivel] ?? const ResumoNivel();

  EstadoNivel estadoDoNivel(NivelTrilha nivel) {
    if (nivel.index < this.nivel.index || terminado) {
      return EstadoNivel.concluido;
    }
    return nivel == this.nivel ? EstadoNivel.atual : EstadoNivel.bloqueado;
  }

  EstadoNo estadoDoNo(NivelTrilha nivel, int no) {
    return switch (estadoDoNivel(nivel)) {
      EstadoNivel.concluido => EstadoNo.feito,
      EstadoNivel.bloqueado => EstadoNo.bloqueado,
      EstadoNivel.atual =>
        no < passo
            ? EstadoNo.feito
            : no == passo
            ? EstadoNo.atual
            : EstadoNo.bloqueado,
    };
  }

  /// Se o nó se pode jogar: o em curso ou um já feito (para rever).
  bool podeJogar(NivelTrilha nivel, int no) =>
      estadoDoNo(nivel, no) != EstadoNo.bloqueado;

  /// Conta uma lição acabada. Só o nó em curso faz avançar; rever um nó já
  /// feito não muda o caminho.
  ProgressoCaminho concluir(NivelTrilha nivel, ResultadoLicao resultado) {
    if (terminado || nivel != this.nivel || resultado.no != passo) {
      return this;
    }
    final novosResumos = {...resumos, nivel: resumo(nivel).mais(resultado)};
    if (!resultado.exame) {
      return ProgressoCaminho(
        nivel: nivel,
        passo: passo + 1,
        resumos: novosResumos,
      );
    }
    final seguinte = nivel.seguinte;
    return ProgressoCaminho(
      nivel: seguinte ?? nivel,
      passo: seguinte == null ? RegrasCaminho.nos : 0,
      resumos: novosResumos,
    );
  }

  Map<String, Object?> toJson() => {
    'nivel': nivel.name,
    'passo': passo,
    'resumos': {
      for (final MapEntry(:key, :value) in resumos.entries)
        key.name: value.toJson(),
    },
  };
}

/// O fim de uma lição, para o Resultado e o Subiu.
class FimLicao {
  const FimLicao({
    required this.disciplina,
    required this.nomeDisciplina,
    required this.nivel,
    required this.resultado,
    required this.avancou,
    required this.resumo,
  });

  /// O id da disciplina (`mat`).
  final String disciplina;

  /// «Matemática».
  final String nomeDisciplina;

  /// O nível da lição.
  final NivelTrilha nivel;
  final ResultadoLicao resultado;

  /// Se era o nó em curso (andou um passo no caminho) ou só uma revisão.
  final bool avancou;

  /// Os números do [nivel] já com esta lição.
  final ResumoNivel resumo;

  /// Acabou o exame do nível: mostra-se o Subiu.
  bool get subiu => avancou && resultado.exame;
}
