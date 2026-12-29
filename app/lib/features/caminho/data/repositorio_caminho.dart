import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/caminho.dart';

/// Onde fica o progresso do Caminho de cada disciplina. Sem servidor por
/// agora: no telemóvel ([RepositorioCaminhoLocal]).
abstract interface class RepositorioCaminho {
  /// O progresso de cada disciplina, pelo id (`mat`, `his`…).
  Map<String, ProgressoCaminho> ler();

  Future<void> guardar(Map<String, ProgressoCaminho> caminhos);
}

/// Guarda em JSON com shared_preferences.
class RepositorioCaminhoLocal implements RepositorioCaminho {
  RepositorioCaminhoLocal(this._prefs);

  /// Mudar a versão se o formato mudar. A [chaveAntiga] (só o nível e o
  /// nó em curso) ainda se lê, para ninguém perder o caminho.
  static const chave = 'dondza.caminho.v2';
  static const chaveAntiga = 'dondza.caminho.v1';

  final SharedPreferencesWithCache _prefs;

  @override
  Map<String, ProgressoCaminho> ler() {
    final texto = _prefs.getString(chave) ?? _prefs.getString(chaveAntiga);
    if (texto == null) return const {};
    try {
      final json = jsonDecode(texto) as Map<String, Object?>;
      return {
        for (final MapEntry(:key, :value) in json.entries)
          key: ProgressoCaminho.fromJson(value! as Map<String, Object?>),
      };
    } on Object catch (erro) {
      // Dados estragados ou de outra versão: recomeça do zero.
      debugPrint('Caminho inválido, a recomeçar: $erro');
      return const {};
    }
  }

  @override
  Future<void> guardar(Map<String, ProgressoCaminho> caminhos) =>
      _prefs.setString(
        chave,
        jsonEncode({
          for (final MapEntry(:key, :value) in caminhos.entries)
            key: value.toJson(),
        }),
      );
}

/// Guarda em memória: testes, e a app antes de `main.dart` ligar o local.
class RepositorioCaminhoMemoria implements RepositorioCaminho {
  RepositorioCaminhoMemoria([this._caminhos = const {}]);

  Map<String, ProgressoCaminho> _caminhos;

  @override
  Map<String, ProgressoCaminho> ler() => _caminhos;

  @override
  Future<void> guardar(Map<String, ProgressoCaminho> caminhos) async =>
      _caminhos = caminhos;
}

final repositorioCaminhoProvider = Provider<RepositorioCaminho>(
  (_) => RepositorioCaminhoMemoria(),
);
