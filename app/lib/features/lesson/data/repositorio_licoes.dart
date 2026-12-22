import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/catalog/repositorio_temas.dart';
import '../../../core/nivel_trilha.dart';
import '../domain/licao.dart';
import 'banco_perguntas.dart';

/// Fonte das lições. Por agora sem backend.
abstract interface class RepositorioLicoes {
  /// A lição de um tema para o sítio da trilha descrito em [context]
  /// (nível, número da lição e se é o teste final).
  Future<Licao> nextLesson(String categoryId, ContextoLicao context);
}

/// A lição de exemplo `assets/data/licao_demo.json`, com as perguntas
/// tiradas dos ecrãs do design. Serve as capturas e os testes, e os temas
/// que ainda não têm perguntas no banco.
class RepositorioLicoesDemo implements RepositorioLicoes {
  const RepositorioLicoesDemo();

  @override
  Future<Licao> nextLesson(String categoryId, ContextoLicao context) async {
    final raw = await rootBundle.loadString('assets/data/licao_demo.json');
    return Licao.fromJson(jsonDecode(raw) as Map<String, Object?>);
  }
}

/// As lições do banco de perguntas (`assets/data/perguntas/`).
///
/// A lição n da trilha usa a lição n do ficheiro do nível; se a trilha tem
/// mais lições do que o banco, volta ao início. O teste final junta
/// perguntas de todas as lições do nível.
class RepositorioLicoesBanco implements RepositorioLicoes {
  RepositorioLicoesBanco(this._temas);

  final RepositorioTemas _temas;

  /// Os ficheiros já lidos, por caminho.
  final _cache = <String, List<Licao>>{};

  @override
  Future<Licao> nextLesson(String categoryId, ContextoLicao context) async {
    final catalog = await _temas.load();
    final discipline = catalog.disciplineFor(categoryId);
    // Tema sem perguntas no banco (ex.: «Cultura geral»).
    if (discipline == null) {
      return const RepositorioLicoesDemo().nextLesson(categoryId, context);
    }

    final level = context.level ?? NivelTrilha.iniciante;
    final lessons = await _load(BancoPerguntas.path(discipline.id, level));
    if (context.finalTest) {
      return BancoPerguntas.finalTest(lessons, context.unitTitle);
    }
    return lessons[(context.number - 1) % lessons.length];
  }

  Future<List<Licao>> _load(String path) async {
    if (_cache[path] case final lessons?) return lessons;
    final raw = await rootBundle.loadString(path);
    return _cache[path] = BancoPerguntas.lessons(
      jsonDecode(raw) as Map<String, Object?>,
    );
  }
}

final repositorioLicoesProvider = Provider<RepositorioLicoes>(
  (ref) => RepositorioLicoesBanco(ref.watch(repositorioTemasProvider)),
);
