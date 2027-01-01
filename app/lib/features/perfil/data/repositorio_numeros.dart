import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/espera_dados.dart';
import '../domain/numeros_perfil.dart';

/// De onde vêm os números do Perfil. Com servidor, é ele que os conta.
abstract interface class RepositorioNumeros {
  Future<NumerosPerfil> ler();
}

/// Lê os números de exemplo de `assets/data/numeros_perfil.json` (os do
/// PNG do Perfil).
class RepositorioNumerosFalso implements RepositorioNumeros {
  const RepositorioNumerosFalso();

  @override
  Future<NumerosPerfil> ler() async {
    final json = await rootBundle.loadString('assets/data/numeros_perfil.json');
    return NumerosPerfil.fromJson(jsonDecode(json) as Map<String, Object?>);
  }
}

final repositorioNumerosProvider = Provider<RepositorioNumeros>(
  (_) => const RepositorioNumerosFalso(),
);

/// Os números do Perfil. Não repete sozinho: o erro mostra logo
/// «Tentar outra vez».
final numerosPerfilProvider = FutureProvider<NumerosPerfil>(
  (ref) => comEspera(ref.watch(repositorioNumerosProvider).ler()),
  retry: (_, _) => null,
);
