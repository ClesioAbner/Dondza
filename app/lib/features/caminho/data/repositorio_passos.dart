import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/espera_dados.dart';
import '../../disciplinas/domain/disciplina.dart';
import '../domain/passo.dart';

/// De onde vêm os passos das disciplinas e as regras de passar. Primeiro
/// dos ficheiros da app; depois, do servidor (que só manda os passos que a
/// pessoa pode ver), sem mudar os ecrãs.
abstract interface class RepositorioPassos {
  Future<RegrasPassos> regras();

  /// Os passos da disciplina [idFluxo] (`ingles`).
  Future<ConteudoDisciplina> disciplina(String idFluxo);
}

/// Lê `assets/data/passos/`. Guarda o que já leu.
class RepositorioPassosLocal implements RepositorioPassos {
  RepositorioPassosLocal({AssetBundle? bundle, this.soRevistas = kReleaseMode})
    : _bundle = bundle ?? rootBundle;

  static const pasta = 'assets/data/passos';

  final AssetBundle _bundle;

  /// Na versão para a loja, só as perguntas revistas.
  final bool soRevistas;

  Future<RegrasPassos>? _regras;
  final _disciplinas = <String, Future<ConteudoDisciplina>>{};

  Future<Map<String, Object?>> _ler(String ficheiro) async =>
      jsonDecode(await _bundle.loadString('$pasta/$ficheiro'))
          as Map<String, Object?>;

  @override
  Future<RegrasPassos> regras() =>
      _regras ??= _ler('regras.json')
          .then((json) => RegrasPassos.fromJson(json, soRevistas: soRevistas));

  @override
  Future<ConteudoDisciplina> disciplina(String idFluxo) =>
      _disciplinas[idFluxo] ??= _ler('$idFluxo.json')
          .then(ConteudoDisciplina.fromJson);
}

final repositorioPassosProvider = Provider<RepositorioPassos>(
  (_) => RepositorioPassosLocal(),
);

final regrasPassosProvider = FutureProvider<RegrasPassos>(
  (ref) => ref.watch(repositorioPassosProvider).regras(),
);

/// Os passos da disciplina com o id da app (`ing`).
final conteudoProvider = FutureProvider.family<ConteudoDisciplina, String>(
  (ref, id) => comEspera(
    ref
        .watch(repositorioPassosProvider)
        .disciplina(Disciplina.idsFluxo[id] ?? id),
  ),
);
