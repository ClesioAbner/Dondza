/// Volta ao mundo com progresso fixo, para testes e capturas.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dondza/features/mundo/data/repositorio_mundo.dart';
import 'package:dondza/features/mundo/domain/dicas.dart';
import 'package:flutter_riverpod/misc.dart';

import 'quiz_png.dart';

/// Os 18 de Moçambique, pela ordem da viagem.
const lugaresMocambique = [
  'ponte',
  'catedral',
  'estacao',
  'casa_ferro',
  'fortaleza',
  'ponta_ouro',
  'bilene',
  'tofo',
  'bazaruto',
  'macuti',
  'chimanimani',
  'gorongosa',
  'cahora_bassa',
  'gurue',
  'ilha',
  'embondeiro',
  'ibo',
  'meponda',
];

/// Os 14 primeiros feitos: a seguir vem a Ilha de Moçambique (os PNG).
final catorzeFeitos = lugaresMocambique.take(14).toSet();

/// Os carimbos desses 14: 8 províncias e 7 países do Duelo de bandeiras.
const carimbosCatorze = {
  'mz:Maputo Cidade',
  'mz:Maputo Província',
  'mz:Gaza',
  'mz:Inhambane',
  'mz:Sofala',
  'mz:Manica',
  'mz:Tete',
  'mz:Zambézia',
  'ke',
  'br',
  'za',
  'jp',
  'ao',
  'eg',
  'pt',
};

/// Um repositório em memória com este progresso, e as rondas fixas do
/// quiz (as opções baralham-se sempre da mesma maneira).
List<Override> comVolta({
  Set<String> feitos = const {},
  Set<String> carimbos = const {},
  DicasDoDia? dicas,
  RepositorioMundoLocal? repositorio,
}) {
  final repo = repositorio ?? RepositorioMundoLocal(null, null, false);
  // Em memória, guardar acaba logo.
  unawaited(repo.guardarProgresso(feitos: feitos, carimbos: carimbos));
  if (dicas != null) unawaited(repo.guardarDicas(dicas));
  return [repositorioMundoProvider.overrideWithValue(repo), ...quizPng()];
}

/// As perguntas de um lugar, como estão no ficheiro: o enunciado, a certa
/// e uma errada, para os testes responderem.
List<({String pergunta, String certa, String errada, String dica})> respostas(
  String id,
) {
  final json = jsonDecode(
    File(RepositorioMundoLocal.ficheiro).readAsStringSync(),
  ) as Map<String, Object?>;
  final lugar = (json['lugares']! as List)
      .cast<Map<String, Object?>>()
      .firstWhere((l) => l['id'] == id);
  return [
    for (final p in (lugar['perguntas']! as List).cast<Map<String, Object?>>())
      () {
        final opcoes = (p['opcoes']! as List).cast<String>();
        final certa = p['certa']! as int;
        return (
          pergunta: p['pergunta']! as String,
          certa: opcoes[certa],
          errada: opcoes[(certa + 1) % opcoes.length],
          dica: p['dica']! as String,
        );
      }(),
  ];
}
