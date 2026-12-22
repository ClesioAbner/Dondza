import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'progresso_convidado.dart';

/// Onde o progresso fica guardado (no telemóvel).
abstract interface class RepositorioProgresso {
  ProgressoConvidado load();
  Future<void> save(ProgressoConvidado progress);
}

/// Guarda o progresso no telemóvel com shared_preferences (em JSON).
class RepositorioProgressoLocal implements RepositorioProgresso {
  RepositorioProgressoLocal(this._prefs);

  /// Chave única: mudar a versão se o formato mudar.
  static const key = 'dondza.progress.v1';

  final SharedPreferencesWithCache _prefs;

  @override
  ProgressoConvidado load() {
    final raw = _prefs.getString(key);
    if (raw == null) return const ProgressoConvidado();
    try {
      return ProgressoConvidado.fromJson(
        jsonDecode(raw) as Map<String, Object?>,
      );
    } on Object catch (error) {
      // Dados estragados ou de outra versão: recomeça do zero.
      debugPrint('Progresso inválido, a recomeçar: $error');
      return const ProgressoConvidado();
    }
  }

  @override
  Future<void> save(ProgressoConvidado progress) =>
      _prefs.setString(key, jsonEncode(progress.toJson()));
}

/// Guarda em memória (testes).
class RepositorioProgressoMemoria implements RepositorioProgresso {
  RepositorioProgressoMemoria([this._progress = const ProgressoConvidado()]);

  ProgressoConvidado _progress;

  @override
  ProgressoConvidado load() => _progress;

  @override
  Future<void> save(ProgressoConvidado progress) async => _progress = progress;
}

/// Tem de ser substituído no arranque (ver `main.dart`).
final repositorioProgressoProvider = Provider<RepositorioProgresso>(
  (_) => throw UnimplementedError('repositorioProgressoProvider sem override'),
);
