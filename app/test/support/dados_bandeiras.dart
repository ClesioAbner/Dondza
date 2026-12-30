import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:dondza/features/bandeiras/controlador_bandeiras.dart';
import 'package:dondza/features/bandeiras/data/banco_bandeiras.dart';
import 'package:dondza/features/bandeiras/data/repositorio_progresso_bandeiras.dart';
import 'package:dondza/features/bandeiras/domain/bandeiras.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/misc.dart';

/// Os 46 países do jogo, lidos do ficheiro da app.
final List<PaisBandeira> paisesTeste = [
  for (final p
      in (jsonDecode(
            File('assets/data/jogar/bandeiras.json').readAsStringSync(),
          ) as Map<String, Object?>)['bandeiras']!
          as List)
    PaisBandeira.fromJson(p as Map<String, Object?>),
];

/// Os países já lidos: o jogo abre sem esperar pelo rootBundle (o relógio
/// do Dondo fica todo nas mãos do teste).
class BancoBandeirasTeste implements BancoBandeiras {
  const BancoBandeirasTeste();

  @override
  Future<List<PaisBandeira>> paises() => SynchronousFuture(paisesTeste);
}

/// As Bandeiras com o acaso fixo ([semente]) e o progresso em memória.
List<Override> bandeirasTeste({
  int semente = 1,
  RepositorioProgressoBandeiras? progresso,
}) => [
  bancoBandeirasProvider.overrideWithValue(const BancoBandeirasTeste()),
  sorteBandeirasProvider.overrideWithValue(Random(semente)),
  repositorioProgressoBandeirasProvider.overrideWithValue(
    progresso ?? RepositorioProgressoBandeirasMemoria(),
  ),
];
