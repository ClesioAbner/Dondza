import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'tema.dart';

/// Fonte dos temas e das disciplinas. Por agora sem backend.
abstract interface class RepositorioTemas {
  Future<CatalogoTemas> load();
}

/// Lê os temas de `assets/data/categorias.json` e as disciplinas de
/// `assets/data/disciplinas.json`.
class RepositorioTemasFalso implements RepositorioTemas {
  const RepositorioTemasFalso();

  @override
  Future<CatalogoTemas> load() async {
    final [categories, disciplines] = await Future.wait([
      rootBundle.loadString('assets/data/categorias.json'),
      rootBundle.loadString('assets/data/disciplinas.json'),
    ]);
    return CatalogoTemas.fromJson(
      jsonDecode(categories) as Map<String, Object?>,
      jsonDecode(disciplines) as Map<String, Object?>,
    );
  }
}

final repositorioTemasProvider = Provider<RepositorioTemas>(
  (_) => const RepositorioTemasFalso(),
);

/// Os temas, carregados uma vez.
final catalogoTemasProvider = FutureProvider<CatalogoTemas>(
  (ref) => ref.watch(repositorioTemasProvider).load(),
);
