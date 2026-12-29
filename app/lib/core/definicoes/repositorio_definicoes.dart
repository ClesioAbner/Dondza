import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'definicoes.dart';

/// Onde as definições ficam guardadas.
abstract interface class RepositorioDefinicoes {
  Definicoes ler();
  Future<void> guardar(Definicoes definicoes);
}

/// No telemóvel, com shared_preferences (em JSON).
class RepositorioDefinicoesLocal implements RepositorioDefinicoes {
  RepositorioDefinicoesLocal(this._prefs);

  static const chave = 'dondza.settings.v1';

  final SharedPreferencesWithCache _prefs;

  @override
  Definicoes ler() {
    final texto = _prefs.getString(chave);
    if (texto == null) return const Definicoes();
    try {
      return Definicoes.fromJson(jsonDecode(texto) as Map<String, Object?>);
    } on Object catch (erro) {
      debugPrint('Definições inválidas, a usar as de origem: $erro');
      return const Definicoes();
    }
  }

  @override
  Future<void> guardar(Definicoes definicoes) =>
      _prefs.setString(chave, jsonEncode(definicoes.toJson()));
}

/// Em memória (testes).
class RepositorioDefinicoesMemoria implements RepositorioDefinicoes {
  RepositorioDefinicoesMemoria([this._definicoes = const Definicoes()]);

  Definicoes _definicoes;

  @override
  Definicoes ler() => _definicoes;

  @override
  Future<void> guardar(Definicoes definicoes) async => _definicoes = definicoes;
}

/// Por omissão em memória; `main.dart` põe o local.
final repositorioDefinicoesProvider = Provider<RepositorioDefinicoes>(
  (_) => RepositorioDefinicoesMemoria(),
);

/// As definições atuais. Cada mudança é guardada logo.
class ControladorDefinicoes extends Notifier<Definicoes> {
  @override
  Definicoes build() => ref.watch(repositorioDefinicoesProvider).ler();

  void actualizar(Definicoes Function(Definicoes) mudanca) {
    state = mudanca(state);
    ref.read(repositorioDefinicoesProvider).guardar(state).ignore();
  }
}

final definicoesProvider = NotifierProvider<ControladorDefinicoes, Definicoes>(
  ControladorDefinicoes.new,
);
