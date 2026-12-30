/// O caminho de uma disciplina (`2-caminho`): 3 níveis com 5 passos cada.
/// Os passos fazem-se por ordem; o seguinte só abre com 7 certas em 10 no
/// anterior ([RegrasPassos]). A estrela é o fim do nível. Repetir um passo
/// nunca fecha nada.
library;

import '../../../core/nivel_trilha.dart';
import '../../disciplinas/domain/ronda.dart';
import 'fim_passo.dart';
import 'passo.dart';

export 'fim_passo.dart';

abstract final class RegrasCaminho {
  /// Os passos 1 a 5 de cada nível.
  static const passosPorNivel = 5;

  /// Resultado: «4/5 certas» dá «+40 XP» (fase 2: o XP está escondido).
  static const xpPorCerta = 10;
}

/// Como se desenha um passo no caminho.
enum EstadoNo {
  /// Verde com o visto.
  feito,

  /// Laranja com o número, e o Dondo ao lado. Só há um.
  atual,

  /// Cinzento-verde com o número.
  bloqueado,
}

/// Como se desenha um nível nos separadores do topo.
enum EstadoNivel {
  /// Com o visto verde.
  concluido,

  /// O nível em curso.
  atual,

  /// Com o cadeado.
  bloqueado,
}

/// Os números de um nível, para o Subiu («5/5», «200 XP», «80 %»).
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

  /// Passos passados.
  final int licoes;
  final int xp;
  final int certas;
  final int respondidas;

  /// De 0 a 100.
  int get percentagem =>
      respondidas == 0 ? 0 : (certas * 100 / respondidas).round();

  ResumoNivel mais(ResultadoLicao resultado) => ResumoNivel(
    licoes: licoes + 1,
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

/// Como correu uma Marra («7/10 certas», «1:52»).
class ResultadoLicao {
  const ResultadoLicao({
    required this.no,
    required this.certas,
    required this.total,
    required this.tempo,
    this.tentativa = const TentativaPasso(),
  });

  /// O passo jogado: 0–4 (o passo 1 é o 0).
  final int no;

  /// Certas na primeira resposta a cada pergunta.
  final int certas;
  final int total;
  final Duration tempo;

  /// As perguntas que vieram e as que falhou, para repetir.
  final TentativaPasso tentativa;

  /// Quantas falhou na primeira resposta.
  int get falhadas => total - certas;

  /// O passo de 1 a 5.
  int get numero => no + 1;
  int get xp => certas * RegrasCaminho.xpPorCerta;

  /// «1:52».
  String get textoTempo {
    final segundos = tempo.inSeconds;
    return '${segundos ~/ 60}:${(segundos % 60).toString().padLeft(2, '0')}';
  }
}

/// Até onde o aluno chegou no caminho de uma disciplina: os passos já
/// passados e o melhor resultado de cada um.
///
/// Quem decide o que está aberto será o servidor, a partir dos resultados;
/// a app guarda esta cópia para funcionar sem internet.
class ProgressoCaminho {
  const ProgressoCaminho({
    this.passados = const {},
    this.melhores = const {},
    this.resumos = const {},
    this.tentativas = const {},
  });

  factory ProgressoCaminho.fromJson(Map<String, Object?> json) {
    final resumos = {
      for (final MapEntry(:key, :value)
          in (json['resumos'] as Map<String, Object?>? ?? const {}).entries)
        NivelTrilha.values.byName(key): ResumoNivel.fromJson(
          value! as Map<String, Object?>,
        ),
    };
    // O formato antigo guardava só o nível e o nó em curso.
    if (json.containsKey('nivel')) {
      return ProgressoCaminho(
        passados: _passadosAntigos(
          NivelTrilha.values.byName(json['nivel']! as String),
          json['passo'] as int? ?? 0,
        ),
        resumos: resumos,
      );
    }
    return ProgressoCaminho(
      passados: {...(json['passados'] as List? ?? const []).cast<String>()},
      melhores: {
        for (final MapEntry(:key, :value)
            in (json['melhores'] as Map<String, Object?>? ?? const {}).entries)
          key: value! as int,
      },
      resumos: resumos,
      tentativas: {
        for (final MapEntry(:key, :value)
            in (json['tentativas'] as Map<String, Object?>? ?? const {})
                .entries)
          key: TentativaPasso.fromJson(value! as Map<String, Object?>),
      },
    );
  }

  /// Os passos passados no formato antigo: os níveis antes do [nivel] e os
  /// [passo] primeiros dele (6 era o fim do caminho).
  static Set<String> _passadosAntigos(NivelTrilha nivel, int passo) => {
    for (final n in NivelTrilha.values)
      for (var numero = 1; numero <= RegrasCaminho.passosPorNivel; numero++)
        if (n.index < nivel.index ||
            passo > RegrasCaminho.passosPorNivel ||
            (n == nivel && numero <= passo))
          chave(n, numero),
  };

  /// `iniciante-3`.
  static String chave(NivelTrilha nivel, int numero) => '${nivel.name}-$numero';

  /// As chaves ([chave]) dos passos passados.
  final Set<String> passados;

  /// O melhor número de certas de cada passo jogado.
  final Map<String, int> melhores;

  /// A última Marra de cada passo jogado ([chave]), para repetir.
  final Map<String, TentativaPasso> tentativas;

  TentativaPasso? tentativa(NivelTrilha nivel, int numero) =>
      tentativas[chave(nivel, numero)];

  final Map<NivelTrilha, ResumoNivel> resumos;

  bool passou(NivelTrilha nivel, int numero) =>
      passados.contains(chave(nivel, numero));

  int? melhor(NivelTrilha nivel, int numero) => melhores[chave(nivel, numero)];

  /// Quantos passos de [nivel] já passaram (são sempre os primeiros).
  int passadosNo(NivelTrilha nivel) => [
    for (var n = 1; n <= RegrasCaminho.passosPorNivel; n++)
      if (passou(nivel, n)) n,
  ].length;

  /// Todos os passos passados, somados em todos os níveis.
  int get total => passados.length;

  /// Os 3 níveis passados.
  bool get terminado => NivelTrilha.values.every(_nivelFeito);

  bool _nivelFeito(NivelTrilha nivel) =>
      passadosNo(nivel) >= RegrasCaminho.passosPorNivel;

  /// O nível em curso: o primeiro que ainda tem passos por passar.
  NivelTrilha get nivel => NivelTrilha.values.firstWhere(
    (n) => !_nivelFeito(n),
    orElse: () => NivelTrilha.dificil,
  );

  /// O passo em curso no [nivel], de 0 a 4 (o passo 1 é o 0). Com o
  /// caminho acabado, 5.
  int get passo => terminado ? RegrasCaminho.passosPorNivel : passadosNo(nivel);

  /// Já passou algum passo.
  bool get comecado => passados.isNotEmpty;

  ResumoNivel resumo(NivelTrilha nivel) =>
      resumos[nivel] ?? const ResumoNivel();

  EstadoNivel estadoDoNivel(NivelTrilha nivel) {
    if (_nivelFeito(nivel)) return EstadoNivel.concluido;
    return nivel == this.nivel ? EstadoNivel.atual : EstadoNivel.bloqueado;
  }

  /// O estado do passo [numero] (1–5) de [nivel].
  EstadoNo estadoDoPasso(NivelTrilha nivel, int numero) {
    if (passou(nivel, numero)) return EstadoNo.feito;
    if (nivel == this.nivel && numero == passo + 1) return EstadoNo.atual;
    return EstadoNo.bloqueado;
  }

  /// O passo em curso ou um já passado (para repetir). Um passo fechado
  /// nunca abre: nem por link, nem pelo botão voltar.
  bool podeJogar(NivelTrilha nivel, int numero) =>
      estadoDoPasso(nivel, numero) != EstadoNo.bloqueado;

  /// Conta uma Marra. Guarda o melhor resultado e, com as certas que
  /// [regras] pedem, passa o passo. Num passo fechado não muda nada;
  /// repetir um passo já passado nunca o fecha.
  ProgressoCaminho registar(
    NivelTrilha nivel,
    ResultadoLicao resultado,
    RegrasPassos regras,
  ) {
    final numero = resultado.numero;
    if (!podeJogar(nivel, numero)) return this;
    final k = chave(nivel, numero);
    final antes = melhores[k];
    final novos = antes != null && antes >= resultado.certas
        ? melhores
        : {...melhores, k: resultado.certas};
    final passaAgora =
        !passou(nivel, numero) && regras.passou(resultado.certas);
    return ProgressoCaminho(
      passados: passaAgora ? {...passados, k} : passados,
      melhores: novos,
      resumos: passaAgora
          ? {...resumos, nivel: resumo(nivel).mais(resultado)}
          : resumos,
      tentativas: {...tentativas, k: resultado.tentativa},
    );
  }

  Map<String, Object?> toJson() => {
    'passados': [...passados]..sort(),
    'melhores': melhores,
    'resumos': {
      for (final MapEntry(:key, :value) in resumos.entries)
        key.name: value.toJson(),
    },
    'tentativas': {
      for (final MapEntry(:key, :value) in tentativas.entries)
        key: value.toJson(),
    },
  };
}

/// O fim de uma Marra, para o resultado (`13-quiz-e-passos`).
class FimLicao {
  const FimLicao({
    required this.disciplina,
    required this.nomeDisciplina,
    required this.nivel,
    required this.resultado,
    required this.avancou,
    required this.resumo,
    required this.tipo,
    this.erradas = const [],
    this.repeticao = (falhadas: 0, novas: 0, certas: 0),
  });

  /// O id da disciplina (`mat`).
  final String disciplina;

  /// «Matemática».
  final String nomeDisciplina;

  /// O nível do passo.
  final NivelTrilha nivel;
  final ResultadoLicao resultado;

  /// Se passou agora um passo novo (o Dondo anda no caminho).
  final bool avancou;

  /// Os números do [nivel] já com esta Marra.
  final ResumoNivel resumo;

  /// Qual dos 7 resultados se mostra.
  final TipoFim tipo;

  /// As que falhou, com a resposta certa: «Rever as 2 que falhei».
  final List<RespostaDada> erradas;

  /// De onde vêm as perguntas se tentar outra vez.
  final ContaRepeticao repeticao;
}
