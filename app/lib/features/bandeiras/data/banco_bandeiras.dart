import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/espera_dados.dart';
import '../domain/bandeiras.dart';

/// Os 46 países do jogo (`assets/data/jogar/bandeiras.json`), das mais
/// perto para as mais longe. Acrescentar um país (e a imagem) não obriga a
/// mudar código. Está no telemóvel: o Sozinho e o Dondo jogam sem
/// internet.
abstract interface class BancoBandeiras {
  Future<List<PaisBandeira>> paises();
}

class BancoBandeirasLocal implements BancoBandeiras {
  BancoBandeirasLocal({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static const ficheiro = 'assets/data/jogar/bandeiras.json';

  final AssetBundle _bundle;
  Future<List<PaisBandeira>>? _paises;

  @override
  Future<List<PaisBandeira>> paises() => _paises ??= _bundle
      .loadString(ficheiro)
      .then((texto) {
        final json = jsonDecode(texto) as Map<String, Object?>;
        return [
          for (final p
              in (json['bandeiras']! as List).cast<Map<String, Object?>>())
            PaisBandeira.fromJson(p),
        ];
      })
      .catchError((Object erro, StackTrace pilha) {
        // «Tentar outra vez» lê de novo.
        _paises = null;
        Error.throwWithStackTrace(erro, pilha);
      });
}

final bancoBandeirasProvider = Provider<BancoBandeiras>(
  (_) => BancoBandeirasLocal(),
);

final paisesBandeirasProvider = FutureProvider<List<PaisBandeira>>(
  (ref) => comEspera(ref.watch(bancoBandeirasProvider).paises()),
);
