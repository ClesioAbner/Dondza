/// Volta ao mundo com progresso fixo, para testes e capturas.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dondza/features/mundo/controlador_mundo.dart';
import 'package:dondza/features/mundo/data/repositorio_mundo.dart';
import 'package:dondza/features/mundo/domain/dicas.dart';
import 'package:dondza/features/mundo/domain/lugar.dart';
import 'package:flutter_riverpod/misc.dart';

import 'quiz_png.dart';
import 'sessao.dart';

/// O ficheiro dos lugares, lido uma vez.
final _json = jsonDecode(
  File(RepositorioMundoLocal.ficheiro).readAsStringSync(),
) as Map<String, Object?>;

/// Todos os lugares do ficheiro.
final lugaresTeste = [
  for (final l in _json['lugares']! as List)
    Lugar.fromJson(l as Map<String, Object?>),
];

/// As 8 zonas do ficheiro.
final zonasTeste = [
  for (final z in _json['zonas']! as List)
    Zona.fromJson(z as Map<String, Object?>),
];

/// Os ids dos lugares de [zona], pela ordem.
List<String> lugaresDaZona(String zona) =>
    zonasTeste.firstWhere((z) => z.id == zona).lugares;

/// Os 18 de Moçambique, pela ordem da viagem.
final lugaresMocambique = [
  for (final z in zonasTeste)
    if (z.emMocambique) ...z.lugares,
];

/// Todos os 34.
final todosOsLugares = [for (final z in zonasTeste) ...z.lugares];

/// Os 4 primeiros feitos (como nas referências): a seguir vem a Fortaleza.
final quatroFeitos = lugaresDaZona('maputo').take(4).toSet();

/// As perguntas de um lugar, como estão no ficheiro.
List<PerguntaLugar> perguntasDe(String lugar) =>
    lugaresTeste.firstWhere((l) => l.id == lugar).perguntas;

/// Os ids das perguntas de [lugares].
Set<String> certasDe(Iterable<String> lugares) => {
  for (final l in lugares)
    for (final p in perguntasDe(l)) p.id,
};

/// Os carimbos das zonas com todos os lugares em [feitos], no dia dos
/// testes.
Map<String, DateTime> carimbosDe(Set<String> feitos) => {
  for (final z in zonasTeste)
    if (z.lugares.every(feitos.contains)) z.id: agoraTeste,
};

/// Como está a capa (`0-capa`) ao abrir a Volta.
enum CapaTeste {
  /// Nunca tocou em «Embarcar»: a capa fica até lá (no teste, não segue
  /// sozinha ao fim de 3 s, para se poder ver).
  primeira,

  /// Nunca tocou em «Embarcar», com os 3 s verdadeiros.
  primeiraSozinha,

  /// Já embarcou noutro dia: a capa aparece 900 ms e segue.
  depois,

  /// Já foi vista nesta sessão: não aparece.
  vista,
}

class _CapaVista extends ControladorCapa {
  @override
  bool build() => true;
}

/// Um repositório em memória com este progresso, e as rondas fixas do
/// quiz. [feitos] são lugares com as 6 certas; [certas], perguntas soltas.
/// Sem [carimbos], ganham-se os das zonas completas em [feitos].
List<Override> comVolta({
  Set<String> feitos = const {},
  Set<String> certas = const {},
  Map<String, DateTime>? carimbos,
  DicasDoDia? dicas,
  RepositorioMundoLocal? repositorio,
  CapaTeste capa = CapaTeste.vista,
}) {
  final repo = repositorio ?? RepositorioMundoLocal(null, null, false);
  // Em memória, guardar acaba logo.
  unawaited(
    repo.guardarProgresso((
      certas: {...certas, ...certasDe(feitos)},
      carimbos: carimbos ?? carimbosDe(feitos),
    )),
  );
  if (dicas != null) unawaited(repo.guardarDicas(dicas));
  final primeiraVez =
      capa == CapaTeste.primeira || capa == CapaTeste.primeiraSozinha;
  if (!primeiraVez) unawaited(repo.marcarEmbarque());
  return [
    repositorioMundoProvider.overrideWithValue(repo),
    if (capa == CapaTeste.primeira)
      tempoCapaProvider.overrideWithValue(
        (primeira) => primeira ? null : const Duration(milliseconds: 900),
      ),
    if (capa == CapaTeste.vista) capaVistaProvider.overrideWith(_CapaVista.new),
    ...quizPng(),
  ];
}
