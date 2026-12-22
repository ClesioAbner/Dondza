import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/resumo_perfil.dart';

/// Os dados do perfil que vêm do servidor (liga, medalhas, estatísticas).
abstract interface class RepositorioPerfil {
  Future<ResumoPerfil> load();
}

/// Sem backend: lê `assets/data/perfil.json`.
class RepositorioPerfilFalso implements RepositorioPerfil {
  const RepositorioPerfilFalso();

  @override
  Future<ResumoPerfil> load() async {
    final raw = await rootBundle.loadString('assets/data/perfil.json');
    return ResumoPerfil.fromJson(jsonDecode(raw) as Map<String, Object?>);
  }
}

final repositorioPerfilProvider = Provider<RepositorioPerfil>(
  (_) => const RepositorioPerfilFalso(),
);

/// O resumo do perfil, carregado uma vez.
final resumoPerfilProvider = FutureProvider<ResumoPerfil>(
  (ref) => ref.watch(repositorioPerfilProvider).load(),
);
