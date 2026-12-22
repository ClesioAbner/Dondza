import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/nivel_trilha.dart';
import '../domain/unidade_trilha.dart';

/// Fonte das unidades da trilha. Por agora sem backend.
abstract interface class RepositorioTrilha {
  /// A unidade atual de cada nível.
  Future<Map<NivelTrilha, UnidadeTrilha>> load();
}

/// Lê as unidades de `assets/data/trilha.json`.
class RepositorioTrilhaFalso implements RepositorioTrilha {
  const RepositorioTrilhaFalso();

  @override
  Future<Map<NivelTrilha, UnidadeTrilha>> load() async {
    final raw = await rootBundle.loadString('assets/data/trilha.json');
    final json = jsonDecode(raw) as Map<String, Object?>;
    final units = [
      for (final item in json['units']! as List<Object?>)
        UnidadeTrilha.fromJson(item! as Map<String, Object?>),
    ];
    return {for (final unit in units) unit.level: unit};
  }
}

final repositorioTrilhaProvider = Provider<RepositorioTrilha>(
  (_) => const RepositorioTrilhaFalso(),
);

/// As unidades da trilha, carregadas uma vez.
final unidadesTrilhaProvider = FutureProvider<Map<NivelTrilha, UnidadeTrilha>>(
  (ref) => ref.watch(repositorioTrilhaProvider).load(),
);
