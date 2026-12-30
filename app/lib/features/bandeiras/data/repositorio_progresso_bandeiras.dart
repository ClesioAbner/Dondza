import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/bandeiras.dart';

/// O que a pessoa leva das Bandeiras: as que conhece e o nível do Dondo.
class ProgressoBandeiras {
  const ProgressoBandeiras({
    this.conhecidas = const ConhecidasBandeiras(),
    this.nivelDondo = RegrasBandeiras.dondoInicio,
  });

  factory ProgressoBandeiras.fromJson(Map<String, Object?> json) =>
      ProgressoBandeiras(
        conhecidas: ConhecidasBandeiras.fromJson(
          json['conhecidas'] as Map<String, Object?>? ?? const {},
        ),
        nivelDondo: (json['nivelDondo'] as int? ?? RegrasBandeiras.dondoInicio)
            .clamp(RegrasBandeiras.dondoMinimo, RegrasBandeiras.dondoMaximo),
      );

  final ConhecidasBandeiras conhecidas;

  /// Quantas acerta o Dondo no próximo jogo (4 a 9).
  final int nivelDondo;

  ProgressoBandeiras copyWith({
    ConhecidasBandeiras? conhecidas,
    int? nivelDondo,
  }) => ProgressoBandeiras(
    conhecidas: conhecidas ?? this.conhecidas,
    nivelDondo: nivelDondo ?? this.nivelDondo,
  );

  Map<String, Object?> toJson() => {
    'conhecidas': conhecidas.toJson(),
    'nivelDondo': nivelDondo,
  };
}

/// Onde fica o progresso das Bandeiras. Fica na conta (servidor, depois) e
/// uma cópia no telemóvel ([RepositorioProgressoBandeirasLocal]).
abstract interface class RepositorioProgressoBandeiras {
  ProgressoBandeiras ler();

  Future<void> guardar(ProgressoBandeiras progresso);
}

/// Guarda em JSON com shared_preferences.
class RepositorioProgressoBandeirasLocal
    implements RepositorioProgressoBandeiras {
  RepositorioProgressoBandeirasLocal(this._prefs);

  static const chave = 'dondza.bandeiras.v1';

  final SharedPreferencesWithCache _prefs;

  @override
  ProgressoBandeiras ler() {
    final texto = _prefs.getString(chave);
    if (texto == null) return const ProgressoBandeiras();
    try {
      return ProgressoBandeiras.fromJson(
        jsonDecode(texto) as Map<String, Object?>,
      );
    } on Object catch (erro) {
      debugPrint('Bandeiras inválidas, a recomeçar: $erro');
      return const ProgressoBandeiras();
    }
  }

  @override
  Future<void> guardar(ProgressoBandeiras progresso) =>
      _prefs.setString(chave, jsonEncode(progresso.toJson()));
}

/// Guarda em memória: testes, e a app antes de `main.dart` ligar o local.
class RepositorioProgressoBandeirasMemoria
    implements RepositorioProgressoBandeiras {
  RepositorioProgressoBandeirasMemoria([
    this._progresso = const ProgressoBandeiras(),
  ]);

  ProgressoBandeiras _progresso;

  @override
  ProgressoBandeiras ler() => _progresso;

  @override
  Future<void> guardar(ProgressoBandeiras progresso) async =>
      _progresso = progresso;
}

final repositorioProgressoBandeirasProvider =
    Provider<RepositorioProgressoBandeiras>(
      (_) => RepositorioProgressoBandeirasMemoria(),
    );

/// O progresso das Bandeiras, lido do telemóvel e guardado a cada jogo.
class ControladorProgressoBandeiras extends Notifier<ProgressoBandeiras> {
  @override
  ProgressoBandeiras build() =>
      ref.watch(repositorioProgressoBandeirasProvider).ler();

  /// Um jogo acabou: as [acertadas] contam; contra o Dondo, o nível dele
  /// muda com o resultado.
  Future<void> registar({
    required Iterable<String> acertadas,
    ({int tu, int dondo})? contraDondo,
  }) async {
    state = state.copyWith(
      conhecidas: state.conhecidas.depoisDoJogo(acertadas),
      nivelDondo: contraDondo == null
          ? null
          : proximoNivelDondo(
              state.nivelDondo,
              tu: contraDondo.tu,
              dondo: contraDondo.dondo,
            ),
    );
    await ref.read(repositorioProgressoBandeirasProvider).guardar(state);
  }
}

final progressoBandeirasProvider =
    NotifierProvider<ControladorProgressoBandeiras, ProgressoBandeiras>(
      ControladorProgressoBandeiras.new,
    );
