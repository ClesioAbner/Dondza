import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/espera_dados.dart';
import '../../../core/nivel_trilha.dart';
import '../../caminho/data/repositorio_passos.dart';
import '../../disciplinas/domain/disciplina.dart';
import '../domain/aula.dart';

/// As explicações e os aquecimentos de cada disciplina. Sem servidor por
/// agora: [RepositorioAulasLocal] lê `assets/data/aprender/`.
abstract interface class RepositorioAulas {
  /// A aula da disciplina [id] (o id curto da app, `mat`); `null` se não
  /// tem.
  Future<Aula?> aula(String id);
}

class RepositorioAulasLocal implements RepositorioAulas {
  RepositorioAulasLocal({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static const ficheiro = 'assets/data/aprender/disciplinas.json';

  final AssetBundle _bundle;

  /// As aulas lidas, pelo id do fluxo. Se a leitura falha, esquece-a
  /// (também na cache do [AssetBundle]): «Tentar outra vez» lê de novo.
  Future<Map<String, Aula>>? _leitura;

  Future<Map<String, Aula>> get _aulas =>
      _leitura ??= _ler().catchError((Object erro, StackTrace pilha) {
        _leitura = null;
        _bundle.evict(ficheiro);
        Error.throwWithStackTrace(erro, pilha);
      });

  Future<Map<String, Aula>> _ler() async {
    final texto = await _bundle.loadString(ficheiro);
    final lista = jsonDecode(texto) as List;
    final aulas = [
      for (final item in lista) Aula.deJson(item as Map<String, dynamic>),
    ];
    return {for (final aula in aulas) aula.idFluxo: aula};
  }

  @override
  Future<Aula?> aula(String id) async =>
      (await _aulas)[Disciplina.idsFluxo[id] ?? id];
}

final repositorioAulasProvider = Provider<RepositorioAulas>(
  (ref) => RepositorioAulasLocal(),
);

/// A aula de uma disciplina pelo id curto (`mat`).
final aulaProvider = FutureProvider.family<Aula?, String>(
  (ref, id) => comEspera(ref.watch(repositorioAulasProvider).aula(id)),
);

/// Um passo de uma disciplina: o id curto (`mat`), o nível e o número
/// (1–5).
typedef QualPasso = ({String id, NivelTrilha nivel, int numero});

/// A aula de um passo, para o Percebe e o Experimenta; `null` se a
/// disciplina ou o passo não estão escritos.
final aulaDoPassoProvider = FutureProvider.family<Aula?, QualPasso>((
  ref,
  qual,
) async {
  final disciplina = await ref.watch(aulaProvider(qual.id).future);
  final conteudo = await ref.watch(conteudoProvider(qual.id).future);
  final passo = conteudo.passo(qual.nivel, qual.numero);
  if (disciplina == null || passo == null) return null;
  return Aula.doPasso(disciplina, passo);
});
