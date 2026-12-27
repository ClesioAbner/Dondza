import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/atividade.dart';

/// Onde fica a actividade dos últimos dias (a lista «Hoje»). Sem servidor
/// por agora: no telemóvel ([RepositorioAtividadeLocal]).
abstract interface class RepositorioAtividade {
  List<Atividade> ler();

  Future<void> guardar(List<Atividade> atividades);
}

/// Guarda em JSON com shared_preferences.
class RepositorioAtividadeLocal implements RepositorioAtividade {
  RepositorioAtividadeLocal(this._prefs);

  /// Mudar a versão se o formato mudar.
  static const chave = 'dondza.atividade.v1';

  final SharedPreferencesWithCache _prefs;

  @override
  List<Atividade> ler() {
    final texto = _prefs.getString(chave);
    if (texto == null) return const [];
    try {
      return [
        for (final item in jsonDecode(texto) as List<Object?>)
          Atividade.fromJson(item! as Map<String, Object?>),
      ];
    } on Object catch (erro) {
      debugPrint('Actividade inválida, a recomeçar: $erro');
      return const [];
    }
  }

  @override
  Future<void> guardar(List<Atividade> atividades) => _prefs.setString(
    chave,
    jsonEncode([for (final atividade in atividades) atividade.toJson()]),
  );
}

/// Guarda em memória: testes, e a app antes de `main.dart` ligar o local.
class RepositorioAtividadeMemoria implements RepositorioAtividade {
  RepositorioAtividadeMemoria([this._atividades = const []]);

  List<Atividade> _atividades;

  @override
  List<Atividade> ler() => _atividades;

  @override
  Future<void> guardar(List<Atividade> atividades) async =>
      _atividades = atividades;
}

final repositorioAtividadeProvider = Provider<RepositorioAtividade>(
  (_) => RepositorioAtividadeMemoria(),
);
