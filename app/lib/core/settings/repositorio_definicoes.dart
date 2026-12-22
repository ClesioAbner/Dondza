import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'definicoes.dart';

/// Onde as definições ficam guardadas.
abstract interface class RepositorioDefinicoes {
  Definicoes load();
  Future<void> save(Definicoes settings);
}

/// No telemóvel, com shared_preferences (em JSON).
class RepositorioDefinicoesLocal implements RepositorioDefinicoes {
  RepositorioDefinicoesLocal(this._prefs);

  static const key = 'dondza.settings.v1';

  final SharedPreferencesWithCache _prefs;

  @override
  Definicoes load() {
    final raw = _prefs.getString(key);
    if (raw == null) return const Definicoes();
    try {
      return Definicoes.fromJson(jsonDecode(raw) as Map<String, Object?>);
    } on Object catch (error) {
      debugPrint('Definições inválidas, a usar as de origem: $error');
      return const Definicoes();
    }
  }

  @override
  Future<void> save(Definicoes settings) =>
      _prefs.setString(key, jsonEncode(settings.toJson()));
}

/// Em memória (testes e convidado sem armazenamento).
class RepositorioDefinicoesMemoria implements RepositorioDefinicoes {
  RepositorioDefinicoesMemoria([this._settings = const Definicoes()]);

  Definicoes _settings;

  @override
  Definicoes load() => _settings;

  @override
  Future<void> save(Definicoes settings) async => _settings = settings;
}

/// Por omissão em memória; `main.dart` põe o local.
final repositorioDefinicoesProvider = Provider<RepositorioDefinicoes>(
  (_) => RepositorioDefinicoesMemoria(),
);

/// As definições atuais. Cada mudança é guardada logo.
class ControladorDefinicoes extends Notifier<Definicoes> {
  @override
  Definicoes build() => ref.watch(repositorioDefinicoesProvider).load();

  void update(Definicoes Function(Definicoes) change) {
    state = change(state);
    ref.read(repositorioDefinicoesProvider).save(state).ignore();
  }
}

final definicoesProvider = NotifierProvider<ControladorDefinicoes, Definicoes>(
  ControladorDefinicoes.new,
);
