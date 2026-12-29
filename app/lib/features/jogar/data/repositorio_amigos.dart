import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/amigo.dart';
import '../domain/jogador.dart';

/// Os amigos e os desafios. Sem servidor por agora: [RepositorioAmigosFalso].
abstract interface class RepositorioAmigos {
  /// Os amigos, com a última batalha de cada um.
  Future<List<Amigo>> amigos();

  /// Manda o desafio com a [frase] (uma das frases prontas). O servidor
  /// manda a notificação; se o amigo não estiver ligado, o desafio espera
  /// [esperaDesafio]. Devolve se o amigo está ligado agora.
  Future<bool> desafiar(Amigo amigo, String frase);
}

/// Quanto tempo um desafio espera por um amigo que não está ligado.
const esperaDesafio = Duration(hours: 24);

/// Sem servidor: quatro amigos de exemplo.
class RepositorioAmigosFalso implements RepositorioAmigos {
  RepositorioAmigosFalso({List<Amigo>? amigos}) : _amigos = amigos ?? exemplo;

  final List<Amigo> _amigos;

  /// Os desafios mandados (para os testes).
  final enviados = <({String amigo, String frase})>[];

  static const exemplo = [
    Amigo(
      jogador: Jogador(id: 'ad', nome: 'Adélia', iniciais: 'AD'),
      ultima: (tu: 6, ele: 4),
    ),
    Amigo(
      jogador: Jogador(id: 'ne', nome: 'Nelson', iniciais: 'NE'),
      ultima: (tu: 4, ele: 5),
    ),
    Amigo(
      jogador: Jogador(id: 'ce', nome: 'Célia', iniciais: 'CE'),
      ultima: (tu: 3, ele: 3),
    ),
    Amigo(
      jogador: Jogador(id: 'iv', nome: 'Ivan', iniciais: 'IV'),
    ),
  ];

  @override
  Future<List<Amigo>> amigos() async => _amigos;

  @override
  Future<bool> desafiar(Amigo amigo, String frase) async {
    enviados.add((amigo: amigo.jogador.id, frase: frase));
    // Sem servidor, ninguém está ligado: o desafio fica à espera.
    return false;
  }
}

final repositorioAmigosProvider = Provider<RepositorioAmigos>(
  (_) => RepositorioAmigosFalso(),
);

/// Os amigos, já com quem te ganhou primeiro.
final amigosProvider = FutureProvider.autoDispose<List<Amigo>>(
  (ref) async =>
      Amigo.ordenar(await ref.watch(repositorioAmigosProvider).amigos()),
  retry: (_, _) => null,
);

/// As frases prontas, lidas uma vez.
final frasesDesafioProvider = FutureProvider<FrasesDesafio>((ref) async {
  final texto = await rootBundle.loadString(
    'assets/data/jogar/frases_desafio.json',
  );
  return FrasesDesafio.fromJson(jsonDecode(texto) as Map<String, Object?>);
}, retry: (_, _) => null);
