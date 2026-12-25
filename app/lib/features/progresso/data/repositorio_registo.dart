import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/registo_estudo.dart';

/// Onde ficam as respostas de cada dia. Sem servidor por agora: no
/// telemóvel ([RepositorioRegistoLocal]).
abstract interface class RepositorioRegisto {
  List<DiaEstudo> ler();

  Future<void> guardar(List<DiaEstudo> dias);
}

/// Guarda em JSON com shared_preferences.
class RepositorioRegistoLocal implements RepositorioRegisto {
  RepositorioRegistoLocal(this._prefs);

  /// Mudar a versão se o formato mudar.
  static const chave = 'dondza.registo.v1';

  final SharedPreferencesWithCache _prefs;

  @override
  List<DiaEstudo> ler() {
    final texto = _prefs.getString(chave);
    if (texto == null) return const [];
    try {
      return [
        for (final dia in jsonDecode(texto) as List<Object?>)
          DiaEstudo.fromJson(dia! as Map<String, Object?>),
      ];
    } on Object catch (erro) {
      debugPrint('Registo inválido, a recomeçar: $erro');
      return const [];
    }
  }

  @override
  Future<void> guardar(List<DiaEstudo> dias) => _prefs.setString(
    chave,
    jsonEncode([for (final dia in dias) dia.toJson()]),
  );
}

/// Guarda em memória: testes, e a app antes de `main.dart` ligar o local.
class RepositorioRegistoMemoria implements RepositorioRegisto {
  RepositorioRegistoMemoria([this._dias = const []]);

  List<DiaEstudo> _dias;

  @override
  List<DiaEstudo> ler() => _dias;

  @override
  Future<void> guardar(List<DiaEstudo> dias) async => _dias = dias;
}

final repositorioRegistoProvider = Provider<RepositorioRegisto>(
  (_) => RepositorioRegistoMemoria(),
);
