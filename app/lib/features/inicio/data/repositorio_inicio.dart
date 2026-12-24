import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/resumo_inicio.dart';

/// Fonte dos dados da Home. Por agora sem servidor.
abstract interface class RepositorioInicio {
  Future<ResumoInicio> load();
}

/// Lê a Home de exemplo de `assets/data/inicio.json` (os valores do PNG).
class RepositorioInicioFalso implements RepositorioInicio {
  const RepositorioInicioFalso();

  @override
  Future<ResumoInicio> load() async {
    final json = await rootBundle.loadString('assets/data/inicio.json');
    return ResumoInicio.fromJson(jsonDecode(json) as Map<String, Object?>);
  }
}

final repositorioInicioProvider = Provider<RepositorioInicio>(
  (_) => const RepositorioInicioFalso(),
);

/// Os dados da Home.
final resumoInicioProvider = FutureProvider<ResumoInicio>(
  (ref) => ref.watch(repositorioInicioProvider).load(),
);
