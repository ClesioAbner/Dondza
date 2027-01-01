import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/espera_dados.dart';
import '../domain/mapa_mocambique.dart';

/// O mapa de Moçambique, lido e convertido uma só vez (Progresso e Volta ao
/// mundo usam o mesmo).
final mapaMocambiqueProvider = FutureProvider<MapaMocambique>((ref) async {
  final texto = await comEspera(
    rootBundle.loadString('assets/data/mundo/mapa_mocambique.json'),
  );
  return MapaMocambique.fromJson(jsonDecode(texto) as Map<String, Object?>);
}, retry: (_, _) => null);
