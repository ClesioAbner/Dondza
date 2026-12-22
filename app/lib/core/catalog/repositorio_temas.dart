import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'tema.dart';

/// Fonte dos temas. Por agora sem backend.
abstract interface class RepositorioTemas {
  Future<CatalogoTemas> load();
}

/// Lê os temas de `assets/data/categorias.json`.
class RepositorioTemasFalso implements RepositorioTemas {
  const RepositorioTemasFalso();

  @override
  Future<CatalogoTemas> load() async {
    final raw = await rootBundle.loadString('assets/data/categorias.json');
    return CatalogoTemas.fromJson(jsonDecode(raw) as Map<String, Object?>);
  }
}

final repositorioTemasProvider = Provider<RepositorioTemas>(
  (_) => const RepositorioTemasFalso(),
);

/// Os temas, carregados uma vez.
final catalogoTemasProvider = FutureProvider<CatalogoTemas>(
  (ref) => ref.watch(repositorioTemasProvider).load(),
);
