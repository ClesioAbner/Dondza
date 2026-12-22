import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/desafios.dart';

/// Batalhas, adversários e avisos da aba Desafios.
abstract interface class RepositorioDesafios {
  Future<Desafios> load();

  /// Procura um adversário para uma batalha rápida (K02) e devolve o id
  /// da pessoa encontrada.
  Future<String> findOpponent();
}

/// Sem backend: lê `assets/data/desafios.json` e «encontra» sempre o
/// primeiro adversário online, ao fim de uns segundos.
class RepositorioDesafiosFalso implements RepositorioDesafios {
  const RepositorioDesafiosFalso({
    this.searchTime = const Duration(seconds: 3),
  });

  final Duration searchTime;

  @override
  Future<Desafios> load() async {
    final raw = await rootBundle.loadString('assets/data/desafios.json');
    return Desafios.fromJson(jsonDecode(raw) as Map<String, Object?>);
  }

  @override
  Future<String> findOpponent() async {
    final data = await load();
    await Future<void>.delayed(searchTime);
    return data.people.firstWhere((p) => p.online).id;
  }
}

final repositorioDesafiosProvider = Provider<RepositorioDesafios>(
  (_) => const RepositorioDesafiosFalso(),
);

/// Há rede? Sem backend a app está sempre ligada; os testes mudam isto
/// para ver o F27.
final ligadoProvider = Provider<bool>((_) => true);
