import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/trail_level.dart';
import '../domain/trail_unit.dart';

/// Fonte das unidades da trilha. Por agora sem backend.
abstract interface class TrailRepository {
  /// A unidade atual de cada nível.
  Future<Map<TrailLevel, TrailUnit>> load();
}

/// Lê as unidades de `assets/data/trilha.json`.
class FakeTrailRepository implements TrailRepository {
  const FakeTrailRepository();

  @override
  Future<Map<TrailLevel, TrailUnit>> load() async {
    final raw = await rootBundle.loadString('assets/data/trilha.json');
    final json = jsonDecode(raw) as Map<String, Object?>;
    final units = [
      for (final item in json['units']! as List<Object?>)
        TrailUnit.fromJson(item! as Map<String, Object?>),
    ];
    return {for (final unit in units) unit.level: unit};
  }
}

final trailRepositoryProvider = Provider<TrailRepository>(
  (_) => const FakeTrailRepository(),
);

/// As unidades da trilha, carregadas uma vez.
final trailUnitsProvider = FutureProvider<Map<TrailLevel, TrailUnit>>(
  (ref) => ref.watch(trailRepositoryProvider).load(),
);
