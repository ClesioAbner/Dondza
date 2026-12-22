import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/licao.dart';

/// Fonte das lições. Por agora sem backend.
abstract interface class RepositorioLicoes {
  /// A próxima lição de um tema.
  Future<Licao> nextLesson(String categoryId);
}

/// Devolve sempre a lição de exemplo `assets/data/licao_demo.json`,
/// com as perguntas tiradas dos ecrãs do design.
class RepositorioLicoesFalso implements RepositorioLicoes {
  const RepositorioLicoesFalso();

  @override
  Future<Licao> nextLesson(String categoryId) async {
    final raw = await rootBundle.loadString('assets/data/licao_demo.json');
    return Licao.fromJson(jsonDecode(raw) as Map<String, Object?>);
  }
}

final repositorioLicoesProvider = Provider<RepositorioLicoes>(
  (_) => const RepositorioLicoesFalso(),
);
