import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/espera_dados.dart';

/// Uma pessoa a quem se agradece: o nome e uma frase a dizer o que fez.
@immutable
class PessoaAgradecida {
  const PessoaAgradecida(this.nome, this.texto);

  final String nome;
  final String texto;
}

/// Um grupo de pessoas («Quem fez», «Os primeiros a experimentar»).
@immutable
class GrupoAgradecido {
  const GrupoAgradecido(this.nome, this.pessoas);

  final String nome;
  final List<PessoaAgradecida> pessoas;
}

/// Os agradecimentos («Khanimambo», `7-agradecimentos`), de
/// `assets/legal/agradecimentos.json`. Só entra quem disse que sim, por
/// escrito; um grupo sem pessoas não aparece.
@immutable
class Agradecimentos {
  const Agradecimentos({
    required this.titulo,
    required this.frase,
    required this.grupos,
    required this.fim,
  });

  factory Agradecimentos.doJson(Map<String, Object?> json) => Agradecimentos(
    titulo: json['titulo']! as String,
    frase: json['frase'] as String? ?? '',
    fim: json['fim'] as String? ?? '',
    grupos: [
      for (final grupo
          in (json['grupos']! as List).cast<Map<String, Object?>>())
        GrupoAgradecido(grupo['nome']! as String, [
          for (final pessoa
              in (grupo['pessoas']! as List).cast<Map<String, Object?>>())
            PessoaAgradecida(
              pessoa['nome']! as String,
              pessoa['texto']! as String,
            ),
        ]),
    ].where((g) => g.pessoas.isNotEmpty).toList(),
  );

  static const ficheiro = 'assets/legal/agradecimentos.json';

  final String titulo;
  final String frase;

  /// Só os grupos com pessoas.
  final List<GrupoAgradecido> grupos;

  /// A frase do fim, a negrito.
  final String fim;
}

/// Os agradecimentos, lidos uma vez.
final agradecimentosProvider = FutureProvider<Agradecimentos>(
  (ref) async => Agradecimentos.doJson(
    jsonDecode(await comEspera(rootBundle.loadString(Agradecimentos.ficheiro)))
        as Map<String, Object?>,
  ),
  retry: (_, _) => null,
);
