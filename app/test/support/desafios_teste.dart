/// Dados dos Desafios para testes: lidos do JSON real, sem esperas.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dondza/features/challenges/controlador_partida.dart';
import 'package:dondza/features/challenges/data/repositorio_desafios.dart';
import 'package:dondza/features/challenges/domain/desafios.dart';
import 'package:dondza/features/challenges/domain/partida.dart';
import 'package:flutter_riverpod/misc.dart';

/// `assets/data/desafios.json`, lido do disco.
Desafios dadosDesafios() => Desafios.fromJson(
  jsonDecode(File('assets/data/desafios.json').readAsStringSync())
      as Map<String, Object?>,
);

/// Repositório com [data] fixos. A procura do K02 só termina quando o
/// teste completar [search] (por omissão, nunca).
class RepositorioDesafiosTeste implements RepositorioDesafios {
  RepositorioDesafiosTeste(this.data, {Completer<String>? search})
    : search = search ?? Completer<String>();

  final Desafios data;
  final Completer<String> search;

  @override
  Future<Desafios> load() async => data;

  @override
  Future<String> findOpponent() => search.future;
}

/// Uma partida já a meio, para abrir o K03, K04, K08 ou K05 diretamente.
class PartidaFixa extends ControladorPartida {
  PartidaFixa(this.initial);

  final Partida initial;

  @override
  Partida? build() => initial;
}

/// Substitui os dados (e, se dada, a partida atual).
List<Override> desafios({Desafios? data, Partida? match}) => [
  repositorioDesafiosProvider.overrideWithValue(
    RepositorioDesafiosTeste(data ?? dadosDesafios()),
  ),
  if (match != null) partidaProvider.overrideWith(() => PartidaFixa(match)),
];

/// Joga as rondas de [match]: `true` acerta, `false` erra, com
/// [seconds] segundos em cada.
Partida jogar(Partida match, List<bool> answers, {int seconds = 6}) {
  var result = match;
  for (final right in answers) {
    final q = result.question;
    result = result.answer(right ? q.correct : (q.correct + 1) % 4, seconds);
  }
  return result;
}
