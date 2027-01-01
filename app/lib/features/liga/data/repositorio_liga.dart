import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/conta/controlador_conta.dart';
import '../../../core/espera_dados.dart';
import '../domain/classificacao.dart';

/// A liga da semana e as classificações.
abstract interface class RepositorioLiga {
  Future<Liga> ler();
}

/// Sem backend: lê `assets/data/liga.json`.
class RepositorioLigaFalso implements RepositorioLiga {
  const RepositorioLigaFalso();

  @override
  Future<Liga> ler() async {
    final texto = await rootBundle.loadString('assets/data/liga.json');
    return Liga.fromJson(jsonDecode(texto) as Map<String, Object?>);
  }
}

final repositorioLigaProvider = Provider<RepositorioLiga>(
  (_) => const RepositorioLigaFalso(),
);

/// A liga carregada uma vez. Não repete sozinha: o erro mostra logo
/// «Tentar outra vez».
final ligaProvider = FutureProvider<Liga>(
  (ref) => comEspera(ref.watch(repositorioLigaProvider).ler()),
  retry: (_, _) => null,
);

/// A linha da própria pessoa usa o nome e a foto do perfil dela. Na escola
/// a linha é a turma: fica igual.
final classificacaoProvider = Provider.family<List<Lugar>?, Ambito>((
  ref,
  ambito,
) {
  final liga = ref.watch(ligaProvider).value;
  if (liga == null) return null;
  final perfil = ref.watch(contaProvider.select((c) => c.perfil));
  return [
    for (final lugar in liga.classificacoes[ambito]!)
      if (lugar.souEu && ambito != Ambito.escola)
        lugar.copyWith(
          nome: perfil?.primeiroNome ?? lugar.nome,
          foto: perfil?.foto,
        )
      else
        lugar,
  ];
});
