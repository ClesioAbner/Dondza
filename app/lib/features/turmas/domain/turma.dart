import 'package:flutter/foundation.dart';

import '../../jogar/domain/jogador.dart';

/// Uma turma encontrada pelo código (`GET /turmas/por-codigo/{codigo}`):
/// o que se mostra em «É esta?» antes de entrar.
@immutable
class Turma {
  const Turma({
    required this.codigo,
    required this.nome,
    required this.pessoas,
    required this.criador,
    this.caras = const [],
    this.souMembro = false,
  });

  /// Os algarismos do código de uma turma.
  static const algarismos = 8;

  /// Só os algarismos de um código escrito ou colado: «4829 1570» e
  /// «4829-1570» dão «48291570». Os zeros à esquerda ficam.
  static String limpar(String texto) => texto.replaceAll(RegExp('[^0-9]'), '');

  /// O texto colado é um código de turma (com ou sem espaços).
  static bool eCodigo(String? texto) =>
      texto != null &&
      limpar(texto).length == algarismos &&
      RegExp(r'^[0-9\s-]+$').hasMatch(texto.trim());

  /// Sempre texto, com os zeros à esquerda («00482915»).
  final String codigo;

  /// «12.ª B».
  final String nome;

  /// Quantas pessoas já lá estão.
  final int pessoas;

  /// O primeiro nome de quem a criou.
  final String criador;

  /// Até três colegas, para as caras do cartão.
  final List<Jogador> caras;

  /// A própria pessoa já lá está: vai directa para a turma.
  final bool souMembro;

  /// «28 colegas, criada por Ayrton».
  String get resumo =>
      '$pessoas ${pessoas == 1 ? 'colega' : 'colegas'}, criada por $criador';
}

/// Não há nenhuma turma com este código (ou o código é antigo).
final class TurmaNaoEncontrada implements Exception {
  const TurmaNaoEncontrada();
}

/// A turma já não tem lugar.
final class TurmaCheia implements Exception {
  const TurmaCheia();
}

/// Códigos errados a mais: o servidor pede para esperar.
final class MuitasTentativas implements Exception {
  const MuitasTentativas();
}
