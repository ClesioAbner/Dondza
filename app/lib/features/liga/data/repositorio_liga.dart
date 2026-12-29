import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/account/controlador_conta.dart';
import '../domain/classificacao.dart';

/// A liga da semana e as classificações.
abstract interface class RepositorioLiga {
  Future<Liga> load();
}

/// Sem backend: lê `assets/data/liga.json`.
class RepositorioLigaFalso implements RepositorioLiga {
  const RepositorioLigaFalso();

  @override
  Future<Liga> load() async {
    final raw = await rootBundle.loadString('assets/data/liga.json');
    return Liga.fromJson(jsonDecode(raw) as Map<String, Object?>);
  }
}

final repositorioLigaProvider = Provider<RepositorioLiga>(
  (_) => const RepositorioLigaFalso(),
);

/// A liga carregada uma vez. Não repete sozinha: o erro mostra logo
/// «Tentar outra vez».
final ligaProvider = FutureProvider<Liga>(
  (ref) => ref.watch(repositorioLigaProvider).load(),
  retry: (_, _) => null,
);

/// A linha da própria pessoa usa o nome e a foto do perfil dela. Na escola
/// a linha é a turma: fica igual.
final classificacaoProvider = Provider.family<List<Lugar>?, Ambito>((
  ref,
  scope,
) {
  final league = ref.watch(ligaProvider).value;
  if (league == null) return null;
  final profile = ref.watch(contaProvider.select((a) => a.profile));
  return [
    for (final place in league.rankings[scope]!)
      if (place.me && scope != Ambito.escola)
        place.copyWith(
          name: profile?.firstName ?? place.name,
          photo: profile?.photo,
        )
      else
        place,
  ];
});
