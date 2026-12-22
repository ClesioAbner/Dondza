import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'guest_progress.dart';

/// Onde o progresso do convidado fica guardado.
abstract interface class ProgressRepository {
  GuestProgress load();
  Future<void> save(GuestProgress progress);
}

/// Guarda o progresso no telemóvel com shared_preferences (em JSON).
class LocalProgressRepository implements ProgressRepository {
  LocalProgressRepository(this._prefs);

  /// Chave única: mudar a versão se o formato mudar.
  static const key = 'dondza.progress.v1';

  final SharedPreferencesWithCache _prefs;

  @override
  GuestProgress load() {
    final raw = _prefs.getString(key);
    if (raw == null) return const GuestProgress();
    try {
      return GuestProgress.fromJson(jsonDecode(raw) as Map<String, Object?>);
    } on Object catch (error) {
      // Dados estragados ou de outra versão: recomeça do zero.
      debugPrint('Progresso inválido, a recomeçar: $error');
      return const GuestProgress();
    }
  }

  @override
  Future<void> save(GuestProgress progress) =>
      _prefs.setString(key, jsonEncode(progress.toJson()));
}

/// Guarda em memória (testes).
class InMemoryProgressRepository implements ProgressRepository {
  InMemoryProgressRepository([this._progress = const GuestProgress()]);

  GuestProgress _progress;

  @override
  GuestProgress load() => _progress;

  @override
  Future<void> save(GuestProgress progress) async => _progress = progress;
}

/// Tem de ser substituído no arranque (ver `main.dart`).
final progressRepositoryProvider = Provider<ProgressRepository>(
  (_) => throw UnimplementedError('progressRepositoryProvider sem override'),
);
