import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/nivel_trilha.dart';
import '../../disciplinas/domain/pergunta_quiz.dart';
import '../../disciplinas/domain/ronda.dart';

/// Uma Marra parada a meio (`4-parar-a-meio`): o passo, as perguntas com
/// as opções pela ordem em que apareceram e as respostas já corrigidas.
/// Quando volta, continua na pergunta seguinte.
class MarraAMeio {
  const MarraAMeio({
    required this.nivel,
    required this.passo,
    required this.perguntas,
    this.respostas = const [],
  });

  /// Guarda a [ronda] do passo [passo] (1–5) de [nivel].
  factory MarraAMeio.daRonda(NivelTrilha nivel, int passo, Ronda ronda) =>
      MarraAMeio(
        nivel: nivel,
        passo: passo,
        perguntas: ronda.perguntas,
        respostas: [for (final r in ronda.respostas) r.correcao],
      );

  factory MarraAMeio.fromJson(Map<String, Object?> json) => MarraAMeio(
    nivel: NivelTrilha.values.byName(json['nivel']! as String),
    passo: json['passo']! as int,
    perguntas: [
      for (final p in (json['perguntas']! as List).cast<Map<String, Object?>>())
        PerguntaQuiz(
          id: p['id']! as String,
          enunciado: p['enunciado']! as String,
          opcoes: (p['opcoes']! as List).cast<String>(),
          nivel: NivelTrilha.values.byName(json['nivel']! as String),
        ),
    ],
    respostas: [
      for (final r in (json['respostas']! as List).cast<Map<String, Object?>>())
        Correcao(
          escolhida: r['escolhida']! as int,
          indiceCerto: r['certa']! as int,
          explicacao: r['explicacao'] as String?,
        ),
    ],
  );

  final NivelTrilha nivel;

  /// De 1 a 5.
  final int passo;
  final List<PerguntaQuiz> perguntas;

  /// As correcções das perguntas já respondidas, pela ordem.
  final List<Correcao> respostas;

  /// Se é do passo [numero] (1–5) de [nivel].
  bool em(NivelTrilha nivel, int numero) =>
      this.nivel == nivel && passo == numero;

  /// A pergunta onde continua, de 1 a 10.
  int get continua => (respostas.length + 1).clamp(1, perguntas.length);

  /// A ronda outra vez. Com todas respondidas, fica na última, já
  /// corrigida: «Próxima» acaba a Marra.
  Ronda get ronda {
    final dadas = [
      for (final (i, correcao) in respostas.indexed)
        RespostaDada(pergunta: perguntas[i], correcao: correcao),
    ];
    if (dadas.length < perguntas.length) {
      return Ronda(
        perguntas: perguntas,
        indice: dadas.length,
        respostas: dadas,
      );
    }
    final ultima = respostas.last;
    return Ronda(
      perguntas: perguntas,
      indice: perguntas.length - 1,
      escolhida: ultima.escolhida,
      correcao: ultima,
      respostas: dadas,
    );
  }

  Map<String, Object?> toJson() => {
    'nivel': nivel.name,
    'passo': passo,
    'perguntas': [
      for (final p in perguntas)
        {'id': p.id, 'enunciado': p.enunciado, 'opcoes': p.opcoes},
    ],
    'respostas': [
      for (final r in respostas)
        {
          'escolhida': r.escolhida,
          'certa': r.indiceCerto,
          'explicacao': ?r.explicacao,
        },
    ],
  };
}

/// Onde ficam as Marras paradas a meio: uma por disciplina. Sem servidor:
/// só no telemóvel.
abstract interface class RepositorioMarra {
  /// As Marras a meio, pelo id da disciplina (`mat`).
  Map<String, MarraAMeio> ler();

  Future<void> guardar(Map<String, MarraAMeio> marras);
}

/// Guarda em JSON com shared_preferences.
class RepositorioMarraLocal implements RepositorioMarra {
  RepositorioMarraLocal(this._prefs);

  static const chave = 'dondza.marra.v1';

  final SharedPreferencesWithCache _prefs;

  @override
  Map<String, MarraAMeio> ler() {
    final texto = _prefs.getString(chave);
    if (texto == null) return const {};
    try {
      return {
        for (final MapEntry(:key, :value)
            in (jsonDecode(texto) as Map<String, Object?>).entries)
          key: MarraAMeio.fromJson(value! as Map<String, Object?>),
      };
    } on Object catch (erro) {
      // Dados estragados: a Marra recomeça, nada mais se perde.
      debugPrint('Marra a meio inválida: $erro');
      return const {};
    }
  }

  @override
  Future<void> guardar(Map<String, MarraAMeio> marras) => _prefs.setString(
    chave,
    jsonEncode({
      for (final MapEntry(:key, :value) in marras.entries) key: value.toJson(),
    }),
  );
}

/// Em memória: testes, e a app antes de `main.dart` ligar o local.
class RepositorioMarraMemoria implements RepositorioMarra {
  RepositorioMarraMemoria([this._marras = const {}]);

  Map<String, MarraAMeio> _marras;

  @override
  Map<String, MarraAMeio> ler() => _marras;

  @override
  Future<void> guardar(Map<String, MarraAMeio> marras) async =>
      _marras = marras;
}

final repositorioMarraProvider = Provider<RepositorioMarra>(
  (_) => RepositorioMarraMemoria(),
);

/// As Marras a meio de todas as disciplinas.
class ControladorMarras extends Notifier<Map<String, MarraAMeio>> {
  @override
  Map<String, MarraAMeio> build() => ref.watch(repositorioMarraProvider).ler();

  Future<void> guardar(String disciplina, MarraAMeio marra) =>
      _mudar({...state, disciplina: marra});

  Future<void> apagar(String disciplina) async {
    if (!state.containsKey(disciplina)) return;
    await _mudar({...state}..remove(disciplina));
  }

  Future<void> _mudar(Map<String, MarraAMeio> marras) async {
    state = marras;
    try {
      await ref.read(repositorioMarraProvider).guardar(marras);
    } on Object catch (erro) {
      // Não guardar só faz recomeçar a Marra: nunca prende o aluno.
      debugPrint('Marra por guardar: $erro');
    }
  }
}

final marrasAMeioProvider =
    NotifierProvider<ControladorMarras, Map<String, MarraAMeio>>(
      ControladorMarras.new,
    );
